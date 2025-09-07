# DorSwitch Management System

A complete web application for managing electrical connection requests with Node.js backend and MySQL database.

## Setup Instructions

### 1. Install Dependencies
```bash
npm install
```

### 2. Database Setup
1. Make sure MySQL is running
2. Run the SQL script to create database and stored procedures:
```bash
mysql -u root -p < db.sql
```

### 3. Configure Database Connection
Update the database credentials in `myRepository.js`:
```javascript
this.pool = mysql.createPool({
    host: 'localhost',
    user: 'your_username',
    password: 'your_password',
    database: 'DorSwitch',
    // ...
});
```

### 4. Add Sample Data
Insert some sample partners and clients for testing:
```sql
INSERT INTO Partner (PartnerID, CompanyName, PhoneNumber, EmailAddress) 
VALUES (1, 'Test Company', '123-456-7890', 'test@company.com');

INSERT INTO Client (CustomerID, PartnerID, PrivateName, FamilyName, PhoneNumber, EmailAddress)
VALUES (1, 1, 'John', 'Doe', '555-0123', 'john@email.com');

INSERT INTO Connection (ConnectionNumber, Street, HomeNumber, City)
VALUES (1001, 'Main St', '123', 'City');

INSERT INTO Meter (MeterNo, ConnectionNumber)
VALUES (2001, 1001);
```

### 5. Start the Server
```bash
npm start
```

The application will be available at `http://localhost:3000`

## Features

- **Home Screen**: Partner login and navigation
- **New Request Submission**: Create new electrical connection requests
- **Reports**: 
  - Request status reports by meter/connection
  - Client status reports with date and status filters
- **Status Updates**: Update request statuses

## API Endpoints

- `POST /api/login` - Partner authentication
- `POST /api/requests` - Create new request
- `GET /api/requests/search` - Search requests by meter/connection
- `GET /api/reports/client-status` - Generate client status reports
- `GET /api/requests/:id` - Get request details
- `PUT /api/requests/:id/status` - Update request status
- `GET /api/statuses` - Get all status options
- `GET /api/request-types` - Get all request types

## Database Schema

The system uses 8 main tables:
- Partner, Client, Connection, Meter, ClientConnections
- Status, RequestTypes, Requests

All database operations use stored procedures for better performance and security.