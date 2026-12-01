require('dotenv').config();
const sql = require('mssql/msnodesqlv8');
const config = {
  server: process.env.DB_SERVER || 'localhost\\SQLEXPRESS',
  database: process.env.DB_NAME || 'LocalDeliveryMarketplace_Team_147',
  driver: 'ODBC Driver 18 for SQL Server',
  options: { trustedConnection: true, trustServerCertificate: true }
};
const connectDB = () => sql.connect(config);
module.exports = {sql, connectDB};
