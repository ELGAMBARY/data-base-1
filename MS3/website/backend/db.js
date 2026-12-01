// Shared connection pool.
// DB_AUTH=windows -> Windows Authentication through msnodesqlv8 (team default, Windows only)
// DB_AUTH=sql     -> SQL Server login through the normal mssql driver (works on Mac / Docker)

const useWindows = (process.env.DB_AUTH || 'windows').toLowerCase() === 'windows';
const sql = useWindows ? require('mssql/msnodesqlv8') : require('mssql');

const SERVER = process.env.DB_SERVER || 'localhost';
const DATABASE = process.env.DB_NAME || 'LocalDeliveryMarketplace_Team_00';

const config = useWindows
  ? {
      connectionString:
        `Driver={${process.env.DB_DRIVER || 'ODBC Driver 17 for SQL Server'}};Server=${SERVER};` +
        `Database=${DATABASE};Trusted_Connection=yes;`,
    }
  : {
      server: SERVER,
      port: Number(process.env.DB_PORT || 1433),
      database: DATABASE,
      user: process.env.DB_USER,
      password: process.env.DB_PASSWORD,
      options: { encrypt: false, trustServerCertificate: true },
    };

let poolPromise = null;

function getPool() {
  if (!poolPromise) {
    poolPromise = new sql.ConnectionPool(config).connect().catch((err) => {
      poolPromise = null; // try again on the next request
      throw err;
    });
  }
  return poolPromise;
}

module.exports = { sql, getPool };
