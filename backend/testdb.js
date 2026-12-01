
const { connectDB } = require('./db');

async function testConnection() {
    let pool;

    try {
        pool = await connectDB();

        console.log('Connected to SQL Server!');

        const result = await pool.request().query(
            'SELECT COUNT(*) AS table_count FROM sys.tables'
        );

        console.log('Number of tables:', result.recordset[0].table_count);

    } catch (error) {
        console.error('Connection failed:', error.message);
    } finally {
        if (pool) {
            await pool.close();
        }
    }
}

testConnection();
