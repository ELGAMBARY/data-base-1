require('dotenv').config();
// Windows: Windows Authentication through msnodesqlv8 (default).
// Mac / Docker: set DB_USER and DB_PASSWORD in .env to use a SQL Server login instead.
const sqlLogin=!!process.env.DB_USER;
const sql=sqlLogin?require('mssql'):require('mssql/msnodesqlv8');
const database=process.env.DB_NAME || 'LocalDeliveryMarketplace_Team_147';
const config=sqlLogin?{
  server: process.env.DB_SERVER || 'localhost',
  port: Number(process.env.DB_PORT) || 1433,
  database, user: process.env.DB_USER, password: process.env.DB_PASSWORD,
  options: { encrypt: false, trustServerCertificate: true }
}:{
  server: process.env.DB_SERVER || 'localhost\\SQLEXPRESS',
  database,
  driver: 'ODBC Driver 18 for SQL Server',
  options: { trustedConnection: true, trustServerCertificate: true }
};
const connectDB = () => sql.connect(config);
module.exports = {sql, connectDB};
