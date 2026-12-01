// callDb(name, args): calls a Milestone 2 procedure, function or view by name.
//
//   await callDb('Issue_Voucher', { customer_id: 3, promo_code: 'SUMMER10', ... })
//   -> { rows, returnValue, value, output }
//
// It asks SQL Server what the object is (procedure / table function / scalar
// function / view) and what its parameters are, then builds the right call:
//   procedure       EXEC name @p1, @p2          -> returnValue = the RETURN code
//   table function  SELECT * FROM name(@p1, @p2) -> rows
//   scalar function SELECT name(@p1) AS value    -> value
//   view            SELECT * FROM name           -> rows
// args keys are the parameter names without "@". A missing one is an error
// that lists the real parameters, so mistakes are easy to spot.

const { sql, getPool } = require('./db');

const cache = new Map();

function sqlType(typeName) {
  switch (typeName) {
    case 'int': return sql.Int;
    case 'bigint': return sql.BigInt;
    case 'bit': return sql.Bit;
    case 'decimal':
    case 'numeric': return sql.Decimal(10, 2);
    // Dates and times are sent as 'YYYY-MM-DD' / 'HH:MM' text and SQL Server
    // converts them, so no time zone can shift the day.
    case 'date':
    case 'datetime':
    case 'time': return sql.VarChar(30);
    default: return sql.VarChar(500); // varchar and char parameters (all ≤ 500 in the script)
  }
}

function convert(value, typeName) {
  if (value === undefined || value === null || value === '') return null;
  if (['int', 'bigint'].includes(typeName)) return parseInt(value, 10);
  if (['decimal', 'numeric'].includes(typeName)) return Number(value);
  if (typeName === 'bit') return value === true || value === 1 || value === '1' || value === 'true';
  return String(value);
}

async function describe(name) {
  if (cache.has(name)) return cache.get(name);
  const pool = await getPool();
  const r = await pool.request().input('name', sql.NVarChar, name).query(`
    SELECT RTRIM(o.type) AS obj_type, p.name AS param, t.name AS type_name, p.is_output
    FROM sys.objects o
    LEFT JOIN sys.parameters p ON p.object_id = o.object_id AND p.parameter_id > 0
    LEFT JOIN sys.types t ON t.user_type_id = p.user_type_id
    WHERE o.object_id = OBJECT_ID(@name)
    ORDER BY p.parameter_id`);
  if (!r.recordset.length) {
    throw new Error(`Database object "${name}" was not found. Run the given database script first.`);
  }
  const info = {
    type: r.recordset[0].obj_type, // P, V, IF, TF, FN
    params: r.recordset
      .filter((x) => x.param)
      .map((x) => ({ name: x.param.slice(1), type: x.type_name, isOutput: !!x.is_output })),
  };
  cache.set(name, info);
  return info;
}

async function callDb(name, args = {}) {
  if (!/^\w+$/.test(name)) throw new Error(`Bad object name ${name}`);
  const info = await describe(name);
  const pool = await getPool();
  const request = pool.request();

  const missing = [];
  for (const p of info.params) {
    if (p.isOutput) request.output(p.name, sqlType(p.type));
    else if (!(p.name in args)) missing.push('@' + p.name);
    else request.input(p.name, sqlType(p.type), convert(args[p.name], p.type));
  }
  if (missing.length) {
    throw new Error(
      `${name}: no value for ${missing.join(', ')}. ` +
      `Its parameters are ${info.params.map((p) => '@' + p.name).join(', ')}.`
    );
  }

  const list = info.params.map((p) => '@' + p.name).join(', ');
  let result;
  if (info.type === 'P') result = await request.execute(name);
  else if (info.type === 'IF' || info.type === 'TF') result = await request.query(`SELECT * FROM dbo.${name}(${list})`);
  else if (info.type === 'FN') result = await request.query(`SELECT dbo.${name}(${list}) AS value`);
  else if (info.type === 'V') result = await request.query(`SELECT * FROM dbo.${name}`);
  else throw new Error(`${name} has unsupported type ${info.type}`);

  return {
    rows: (result.recordsets && result.recordsets[0]) || result.recordset || [],
    returnValue: result.returnValue,
    value: info.type === 'FN' ? result.recordset[0].value : undefined,
    output: result.output || {},
  };
}

module.exports = { callDb };
