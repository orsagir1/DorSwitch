const mysql = require('mysql2/promise');

class MyRepository {
    constructor() {
        this.pool = mysql.createPool({
            host: 'localhost',
            user: 'root',
            password: 'OSmac123!',
            database: 'DorSwitch',
            waitForConnections: true,
            connectionLimit: 10,
            queueLimit: 0
        });
    }

    async createClientAndRequest(partnerID, firstName, lastName, street, homeNumber, city, email, phoneNumber, meterNo, connectionNumber) {
        const [rows] = await this.pool.execute(
            'CALL sp_CreateClientAndRequest(?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
            [partnerID, firstName, lastName, street, homeNumber, city, email, phoneNumber, meterNo, connectionNumber]
        );
        return rows[0];
    }

    async createRequest(partnerID, meterNo, connectionNumber, customerID, requestTypeID) {
        const [rows] = await this.pool.execute(
            'CALL sp_CreateRequest(?, ?, ?, ?, ?)',
            [partnerID, meterNo, connectionNumber, customerID, requestTypeID]
        );
        return rows[0];
    }

    async getRequestsByMeterConnection(meterNo, connectionNumber) {
        const [rows] = await this.pool.execute(
            'CALL sp_GetRequestsByMeterConnection(?, ?)',
            [meterNo || null, connectionNumber || null]
        );
        return rows[0];
    }

    async getClientStatusReport(dateFrom, dateTo, statusName) {
        const [rows] = await this.pool.execute(
            'CALL sp_GetClientStatusReport(?, ?, ?)',
            [dateFrom, dateTo, statusName || null]
        );
        return rows[0];
    }

    async getRequestForUpdate(requestID) {
        const [rows] = await this.pool.execute(
            'CALL sp_GetRequestForUpdate(?)',
            [requestID]
        );
        return rows[0][0];
    }

    async updateRequestStatus(requestID, statusID) {
        const [rows] = await this.pool.execute(
            'CALL sp_UpdateRequestStatus(?, ?)',
            [requestID, statusID]
        );
        return rows[0][0];
    }

    async getAllStatuses() {
        const [rows] = await this.pool.execute('CALL sp_GetAllStatuses()');
        return rows[0];
    }

    async getAllRequestTypes() {
        const [rows] = await this.pool.execute('CALL sp_GetAllRequestTypes()');
        return rows[0];
    }

    async partnerLogin(companyName) {
        const [rows] = await this.pool.execute(
            'CALL sp_PartnerLogin(?)',
            [companyName]
        );
        return rows[0][0];
    }
}

module.exports = MyRepository;