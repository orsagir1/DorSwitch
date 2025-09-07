const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');
const path = require('path');
const MyRepository = require('./myRepository');

const app = express();
const repository = new MyRepository();

app.use(cors());
app.use(bodyParser.json());
app.use(express.static('public'));

// Serve HTML pages
app.get('/', (req, res) => {
    res.sendFile(path.join(__dirname, 'public', 'index.html'));
});

app.get('/new-request', (req, res) => {
    res.sendFile(path.join(__dirname, 'public', 'new-request.html'));
});

app.get('/reports', (req, res) => {
    res.sendFile(path.join(__dirname, 'public', 'reports.html'));
});

app.get('/status-update', (req, res) => {
    res.sendFile(path.join(__dirname, 'public', 'status-update.html'));
});

// API Endpoints
app.post('/api/login', async (req, res) => {
    try {
        const { companyName } = req.body;
        const partner = await repository.partnerLogin(companyName);
        if (partner) {
            res.json({ success: true, partner });
        } else {
            res.json({ success: false, message: 'Partner not found' });
        }
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

app.post('/api/client-requests', async (req, res) => {
    try {
        const { partnerID, firstName, lastName, street, homeNumber, city, email, phoneNumber, meterNo, connectionNumber } = req.body;
        const result = await repository.createClientAndRequest(partnerID, firstName, lastName, street, homeNumber, city, email, phoneNumber, meterNo, connectionNumber);
        res.json(result);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

app.post('/api/requests', async (req, res) => {
    try {
        const { partnerID, meterNo, connectionNumber, customerID, requestTypeID } = req.body;
        const result = await repository.createRequest(partnerID, meterNo, connectionNumber, customerID, requestTypeID);
        res.json(result);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

app.get('/api/requests/search', async (req, res) => {
    try {
        const { meterNo, connectionNumber } = req.query;
        const requests = await repository.getRequestsByMeterConnection(meterNo, connectionNumber);
        res.json(requests);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

app.get('/api/reports/client-status', async (req, res) => {
    try {
        const { dateFrom, dateTo, statusName } = req.query;
        const report = await repository.getClientStatusReport(dateFrom, dateTo, statusName);
        res.json(report);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

app.get('/api/requests/:id', async (req, res) => {
    try {
        const request = await repository.getRequestForUpdate(req.params.id);
        res.json(request);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

app.put('/api/requests/:id/status', async (req, res) => {
    try {
        const { statusID } = req.body;
        const result = await repository.updateRequestStatus(req.params.id, statusID);
        res.json(result);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

app.get('/api/statuses', async (req, res) => {
    try {
        const statuses = await repository.getAllStatuses();
        res.json(statuses);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

app.get('/api/request-types', async (req, res) => {
    try {
        const types = await repository.getAllRequestTypes();
        res.json(types);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
});