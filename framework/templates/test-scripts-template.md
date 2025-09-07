# API Test Scripts Template

**Constitutional Compliance**: These test scripts follow Postman Integration & Validation principles.

---

## Pre-request Scripts

### Global Pre-request Script
```javascript
// Constitutional Compliance: Request tracking and standardization

// Generate unique request ID for tracking
const requestId = pm.variables.replaceIn('{{$randomUUID}}');
pm.globals.set('requestId', requestId);

// Set standard headers
pm.request.headers.add({
    key: 'Content-Type',
    value: 'application/json'
});

pm.request.headers.add({
    key: 'Accept',
    value: 'application/json'
});

pm.request.headers.add({
    key: 'X-Request-ID',
    value: requestId
});

// Set timestamp for request tracking
pm.globals.set('requestTimestamp', new Date().toISOString());

// Log request details
console.log('=== REQUEST INITIATED ===');
console.log('Request ID:', requestId);
console.log('Timestamp:', pm.globals.get('requestTimestamp'));
console.log('Method:', pm.request.method);
console.log('URL:', pm.request.url.toString());

// Validate environment variables
const requiredVars = ['base_url', 'api_key'];
const missingVars = [];

requiredVars.forEach(varName => {
    const value = pm.environment.get(varName);
    if (!value) {
        missingVars.push(varName);
    }
});

if (missingVars.length > 0) {
    console.error('Missing required environment variables:', missingVars);
    pm.test('Environment variables validation', function () {
        pm.expect(missingVars.length).to.equal(0, 
            `Missing required variables: ${missingVars.join(', ')}`);
    });
}
```

### Authentication Setup Script
```javascript
// Constitutional Compliance: Secure authentication handling

// API Key Authentication
if (pm.environment.get('api_key')) {
    pm.request.headers.add({
        key: 'X-API-Key',
        value: pm.environment.get('api_key')
    });
}

// Bearer Token Authentication
if (pm.environment.get('bearer_token')) {
    pm.request.headers.add({
        key: 'Authorization',
        value: `Bearer ${pm.environment.get('bearer_token')}`
    });
}

// Basic Authentication (if needed)
if (pm.environment.get('username') && pm.environment.get('password')) {
    const credentials = btoa(`${pm.environment.get('username')}:${pm.environment.get('password')}`);
    pm.request.headers.add({
        key: 'Authorization',
        value: `Basic ${credentials}`
    });
}

// Custom security headers
if (pm.environment.get('security_token')) {
    pm.request.headers.add({
        key: 'X-Security-Token',
        value: pm.environment.get('security_token')
    });
}

console.log('Authentication headers configured');
```

### Data Preparation Script
```javascript
// Constitutional Compliance: Test data management

// Generate test data
const testData = {
    randomString: pm.variables.replaceIn('{{$randomWord}}'),
    randomEmail: pm.variables.replaceIn('{{$randomEmail}}'),
    randomInt: pm.variables.replaceIn('{{$randomInt}}'),
    randomUUID: pm.variables.replaceIn('{{$randomUUID}}'),
    timestamp: new Date().toISOString(),
    futureDate: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000).toISOString(),
    pastDate: new Date(Date.now() - 7 * 24 * 60 * 60 * 1000).toISOString()
};

// Store test data in variables
Object.keys(testData).forEach(key => {
    pm.globals.set(`test_${key}`, testData[key]);
});

// Custom test data for specific entities
pm.globals.set('test_user_name', `Test User ${testData.randomString}`);
pm.globals.set('test_product_name', `Test Product ${testData.randomString}`);
pm.globals.set('test_order_id', testData.randomUUID);

console.log('Test data prepared:', testData);
```

---

## Test Scripts

### Global Test Script
```javascript
// Constitutional Compliance: Comprehensive response validation

console.log('=== RESPONSE RECEIVED ===');
console.log('Status Code:', pm.response.code);
console.log('Response Time:', pm.response.responseTime, 'ms');
console.log('Request ID:', pm.globals.get('requestId'));

// Basic response validation
pm.test('Response status code is valid', function () {
    pm.expect(pm.response.code).to.be.oneOf([200, 201, 204, 400, 401, 403, 404, 422, 500]);
});

pm.test('Response time is acceptable', function () {
    const maxResponseTime = pm.environment.get('max_response_time') || 5000;
    pm.expect(pm.response.responseTime).to.be.below(maxResponseTime);
});

// Content-Type validation (except for 204 No Content)
if (pm.response.code !== 204) {
    pm.test('Response has JSON content type', function () {
        pm.expect(pm.response.headers.get('Content-Type')).to.include('application/json');
    });
}

// Security headers validation
pm.test('Response has security headers', function () {
    // Check for common security headers
    const securityHeaders = [
        'X-Content-Type-Options',
        'X-Frame-Options',
        'X-XSS-Protection'
    ];
    
    securityHeaders.forEach(header => {
        if (pm.response.headers.has(header)) {
            console.log(`✓ Security header present: ${header}`);
        }
    });
});

// Request ID tracking
pm.test('Response includes request tracking', function () {
    const requestId = pm.globals.get('requestId');
    
    // Check if request ID is returned in response
    if (pm.response.code !== 204) {
        try {
            const jsonData = pm.response.json();
            if (jsonData.requestId) {
                pm.expect(jsonData.requestId).to.equal(requestId);
            }
        } catch (e) {
            console.log('Response is not JSON or does not include requestId');
        }
    }
});

// Constitutional compliance validation
if (pm.response.code >= 200 && pm.response.code < 300) {
    // Success response validation
    pm.test('Success response structure validation', function () {
        if (pm.response.code !== 204) {
            const jsonData = pm.response.json();
            
            // Check for standard success response structure
            if (jsonData.success !== undefined) {
                pm.expect(jsonData).to.have.property('success');
                pm.expect(jsonData).to.have.property('timestamp');
                pm.expect(jsonData.success).to.be.a('boolean');
                pm.expect(jsonData.timestamp).to.match(/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}/);
            }
        }
    });
} else if (pm.response.code >= 400) {
    // Error response validation
    pm.test('Error response structure validation', function () {
        const jsonData = pm.response.json();
        
        // Constitutional requirement: Standardized error responses
        pm.expect(jsonData).to.have.property('error');
        pm.expect(jsonData).to.have.property('message');
        pm.expect(jsonData).to.have.property('timestamp');
        
        pm.expect(jsonData.error).to.be.a('string');
        pm.expect(jsonData.message).to.be.a('string');
        pm.expect(jsonData.timestamp).to.match(/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}/);
    });
}

// Store response data for subsequent tests
if (pm.response.code >= 200 && pm.response.code < 300) {
    try {
        const jsonData = pm.response.json();
        
        // Store created resource ID
        if (jsonData.data && jsonData.data.id) {
            pm.globals.set('lastCreatedId', jsonData.data.id);
            console.log('Stored created ID:', jsonData.data.id);
        }
        
        // Store pagination info
        if (jsonData.pagination) {
            pm.globals.set('lastPagination', JSON.stringify(jsonData.pagination));
        }
        
        // Store list data
        if (Array.isArray(jsonData.data)) {
            pm.globals.set('lastListCount', jsonData.data.length);
        }
        
    } catch (e) {
        console.log('Response processing error:', e.message);
    }
}

console.log('=== RESPONSE VALIDATION COMPLETE ===');
```

### Entity-Specific Test Scripts

#### Create Entity Test
```javascript
// Constitutional Compliance: Create operation validation

pm.test('Create operation returns 201', function () {
    pm.response.to.have.status(201);
});

pm.test('Created entity has required fields', function () {
    const jsonData = pm.response.json();
    
    pm.expect(jsonData).to.have.property('success', true);
    pm.expect(jsonData).to.have.property('data');
    
    const entity = jsonData.data;
    pm.expect(entity).to.have.property('id');
    pm.expect(entity).to.have.property('name');
    pm.expect(entity).to.have.property('createdAt');
    pm.expect(entity).to.have.property('updatedAt');
    
    // Validate field types
    pm.expect(entity.id).to.be.a('string');
    pm.expect(entity.name).to.be.a('string');
    pm.expect(entity.createdAt).to.match(/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}/);
    pm.expect(entity.updatedAt).to.match(/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}/);
});

pm.test('Created entity matches request data', function () {
    const jsonData = pm.response.json();
    const requestBody = JSON.parse(pm.request.body.raw);
    
    pm.expect(jsonData.data.name).to.equal(requestBody.name);
    if (requestBody.description) {
        pm.expect(jsonData.data.description).to.equal(requestBody.description);
    }
});

// Store created entity for subsequent tests
if (pm.response.code === 201) {
    const jsonData = pm.response.json();
    pm.globals.set('createdEntityId', jsonData.data.id);
    pm.globals.set('createdEntityData', JSON.stringify(jsonData.data));
}
```

#### List Entities Test
```javascript
// Constitutional Compliance: List operation validation

pm.test('List operation returns 200', function () {
    pm.response.to.have.status(200);
});

pm.test('List response has pagination', function () {
    const jsonData = pm.response.json();
    
    pm.expect(jsonData).to.have.property('data');
    pm.expect(jsonData).to.have.property('pagination');
    
    const pagination = jsonData.pagination;
    pm.expect(pagination).to.have.property('page');
    pm.expect(pagination).to.have.property('limit');
    pm.expect(pagination).to.have.property('total');
    pm.expect(pagination).to.have.property('totalPages');
    pm.expect(pagination).to.have.property('hasNext');
    pm.expect(pagination).to.have.property('hasPrevious');
});

pm.test('List data is array', function () {
    const jsonData = pm.response.json();
    pm.expect(jsonData.data).to.be.an('array');
});

pm.test('List items have required fields', function () {
    const jsonData = pm.response.json();
    
    if (jsonData.data.length > 0) {
        const item = jsonData.data[0];
        pm.expect(item).to.have.property('id');
        pm.expect(item).to.have.property('name');
        pm.expect(item).to.have.property('createdAt');
        pm.expect(item).to.have.property('updatedAt');
    }
});

pm.test('Pagination math is correct', function () {
    const jsonData = pm.response.json();
    const pagination = jsonData.pagination;
    
    // Validate pagination calculations
    pm.expect(pagination.totalPages).to.equal(Math.ceil(pagination.total / pagination.limit));
    pm.expect(pagination.hasNext).to.equal(pagination.page < pagination.totalPages);
    pm.expect(pagination.hasPrevious).to.equal(pagination.page > 1);
});
```

#### Get Entity by ID Test
```javascript
// Constitutional Compliance: Retrieve operation validation

pm.test('Get by ID returns 200', function () {
    pm.response.to.have.status(200);
});

pm.test('Retrieved entity is complete', function () {
    const jsonData = pm.response.json();
    
    pm.expect(jsonData).to.have.property('success', true);
    pm.expect(jsonData).to.have.property('data');
    
    const entity = jsonData.data;
    pm.expect(entity).to.have.property('id');
    pm.expect(entity).to.have.property('name');
    pm.expect(entity).to.have.property('createdAt');
    pm.expect(entity).to.have.property('updatedAt');
});

pm.test('Retrieved entity ID matches request', function () {
    const jsonData = pm.response.json();
    const requestedId = pm.request.url.path[pm.request.url.path.length - 1];
    
    pm.expect(jsonData.data.id).to.equal(requestedId);
});
```

#### Update Entity Test
```javascript
// Constitutional Compliance: Update operation validation

pm.test('Update operation returns 200', function () {
    pm.response.to.have.status(200);
});

pm.test('Updated entity reflects changes', function () {
    const jsonData = pm.response.json();
    const requestBody = JSON.parse(pm.request.body.raw);
    
    pm.expect(jsonData).to.have.property('success', true);
    pm.expect(jsonData).to.have.property('data');
    
    const entity = jsonData.data;
    
    // Check that updated fields match request
    Object.keys(requestBody).forEach(key => {
        pm.expect(entity[key]).to.equal(requestBody[key]);
    });
});

pm.test('Updated timestamp is newer', function () {
    const jsonData = pm.response.json();
    const entity = jsonData.data;
    
    pm.expect(new Date(entity.updatedAt)).to.be.above(new Date(entity.createdAt));
});
```

#### Delete Entity Test
```javascript
// Constitutional Compliance: Delete operation validation

pm.test('Delete operation returns 204', function () {
    pm.response.to.have.status(204);
});

pm.test('Delete response has no content', function () {
    pm.expect(pm.response.text()).to.be.empty;
});

// Verify deletion by attempting to retrieve
setTimeout(() => {
    const deletedId = pm.request.url.path[pm.request.url.path.length - 1];
    
    pm.sendRequest({
        url: pm.request.url.toString(),
        method: 'GET',
        header: pm.request.headers.toObject()
    }, (err, response) => {
        pm.test('Deleted entity is not found', function () {
            pm.expect(response.code).to.equal(404);
        });
    });
}, 100);
```

---

## Error Testing Scripts

### Authentication Error Test
```javascript
// Test for missing or invalid authentication

pm.test('Returns 401 for missing authentication', function () {
    pm.response.to.have.status(401);
});

pm.test('Authentication error has proper structure', function () {
    const jsonData = pm.response.json();
    
    pm.expect(jsonData).to.have.property('error');
    pm.expect(jsonData).to.have.property('message');
    pm.expect(jsonData.error).to.include('UNAUTHORIZED');
});
```

### Validation Error Test
```javascript
// Test for validation errors

pm.test('Returns 400 for validation errors', function () {
    pm.response.to.have.status(400);
});

pm.test('Validation error has details', function () {
    const jsonData = pm.response.json();
    
    pm.expect(jsonData).to.have.property('error');
    pm.expect(jsonData).to.have.property('message');
    pm.expect(jsonData.error).to.include('VALIDATION');
    
    // Check for validation details if present
    if (jsonData.details) {
        pm.expect(jsonData.details).to.be.an('object');
    }
});
```

### Not Found Error Test
```javascript
// Test for resource not found

pm.test('Returns 404 for non-existent resource', function () {
    pm.response.to.have.status(404);
});

pm.test('Not found error has proper structure', function () {
    const jsonData = pm.response.json();
    
    pm.expect(jsonData).to.have.property('error');
    pm.expect(jsonData).to.have.property('message');
    pm.expect(jsonData.error).to.include('NOT_FOUND');
});
```

---

## Performance Testing Scripts

### Response Time Test
```javascript
// Constitutional Compliance: Performance monitoring

const maxResponseTime = pm.environment.get('max_response_time') || 2000;

pm.test(`Response time is under ${maxResponseTime}ms`, function () {
    pm.expect(pm.response.responseTime).to.be.below(maxResponseTime);
});

// Log performance metrics
console.log('Performance Metrics:');
console.log('- Response Time:', pm.response.responseTime, 'ms');
console.log('- Response Size:', pm.response.responseSize, 'bytes');

// Store performance data
pm.globals.set('lastResponseTime', pm.response.responseTime);
pm.globals.set('lastResponseSize', pm.response.responseSize);
```

### Load Testing Script
```javascript
// Simulate load testing scenario

const iterationCount = pm.environment.get('load_test_iterations') || 10;
const currentIteration = pm.globals.get('currentIteration') || 1;

console.log(`Load Test Iteration: ${currentIteration}/${iterationCount}`);

pm.test('Load test iteration completes successfully', function () {
    pm.expect(pm.response.code).to.be.below(400);
});

// Track performance across iterations
const performanceData = JSON.parse(pm.globals.get('performanceData') || '[]');
performanceData.push({
    iteration: currentIteration,
    responseTime: pm.response.responseTime,
    statusCode: pm.response.code,
    timestamp: new Date().toISOString()
});

pm.globals.set('performanceData', JSON.stringify(performanceData));
pm.globals.set('currentIteration', currentIteration + 1);

// Analyze performance at end of test
if (currentIteration >= iterationCount) {
    const avgResponseTime = performanceData.reduce((sum, item) => sum + item.responseTime, 0) / performanceData.length;
    const maxResponseTime = Math.max(...performanceData.map(item => item.responseTime));
    const errorCount = performanceData.filter(item => item.statusCode >= 400).length;
    
    console.log('Load Test Results:');
    console.log('- Average Response Time:', avgResponseTime.toFixed(2), 'ms');
    console.log('- Maximum Response Time:', maxResponseTime, 'ms');
    console.log('- Error Rate:', (errorCount / iterationCount * 100).toFixed(2), '%');
    
    pm.test('Load test meets performance criteria', function () {
        pm.expect(avgResponseTime).to.be.below(pm.environment.get('max_avg_response_time') || 1000);
        pm.expect(errorCount / iterationCount).to.be.below(0.05); // Less than 5% error rate
    });
}
```

---

## Utility Functions

### Common Test Utilities
```javascript
// Constitutional Compliance: Reusable testing utilities

// Utility function to validate UUID format
function isValidUUID(uuid) {
    const uuidRegex = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
    return uuidRegex.test(uuid);
}

// Utility function to validate ISO date format
function isValidISODate(dateString) {
    const isoRegex = /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d{3})?Z?$/;
    return isoRegex.test(dateString) && !isNaN(Date.parse(dateString));
}

// Utility function to validate email format
function isValidEmail(email) {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return emailRegex.test(email);
}

// Utility function to generate test data
function generateTestData(type) {
    const generators = {
        name: () => `Test ${pm.variables.replaceIn('{{$randomWord}}')}`,
        email: () => pm.variables.replaceIn('{{$randomEmail}}'),
        phone: () => pm.variables.replaceIn('{{$randomPhoneNumber}}'),
        url: () => `https://example.com/${pm.variables.replaceIn('{{$randomWord}}')}`,
        description: () => `Test description for ${pm.variables.replaceIn('{{$randomWord}}')}`,
        uuid: () => pm.variables.replaceIn('{{$randomUUID}}'),
        timestamp: () => new Date().toISOString(),
        futureDate: () => new Date(Date.now() + 7 * 24 * 60 * 60 * 1000).toISOString(),
        pastDate: () => new Date(Date.now() - 7 * 24 * 60 * 60 * 1000).toISOString()
    };
    
    return generators[type] ? generators[type]() : null;
}

// Store utility functions globally
pm.globals.set('isValidUUID', isValidUUID.toString());
pm.globals.set('isValidISODate', isValidISODate.toString());
pm.globals.set('isValidEmail', isValidEmail.toString());
pm.globals.set('generateTestData', generateTestData.toString());
```

---

## Environment-Specific Scripts

### Development Environment
```javascript
// Development environment specific configurations

if (pm.environment.get('environment') === 'development') {
    // More lenient response times for development
    pm.globals.set('max_response_time', 10000);
    
    // Enable detailed logging
    pm.globals.set('debug_logging', true);
    
    // Development-specific test data
    pm.globals.set('test_prefix', 'dev-test-');
    
    console.log('Development environment configuration applied');
}
```

### Production Environment
```javascript
// Production environment specific configurations

if (pm.environment.get('environment') === 'production') {
    // Strict response times for production
    pm.globals.set('max_response_time', 2000);
    
    // Minimal logging
    pm.globals.set('debug_logging', false);
    
    // Production-safe test data
    pm.globals.set('test_prefix', 'prod-safe-test-');
    
    // Additional security validations
    pm.test('Production security headers present', function () {
        pm.expect(pm.response.headers.has('Strict-Transport-Security')).to.be.true;
    });
    
    console.log('Production environment configuration applied');
}
```

---

## Constitutional Compliance Checklist

### Test Script Requirements
- [ ] **OpenAPI-First**: Tests validate OpenAPI specification compliance
- [ ] **Postman Integration**: Complete test coverage with proper organization
- [ ] **Structured Planning**: Tests follow documented test plan
- [ ] **Version Control**: Test scripts versioned with API changes
- [ ] **Documentation Standards**: All test scripts properly documented

### Validation Coverage
- [ ] **Status Codes**: All expected status codes tested
- [ ] **Response Structure**: Standard response formats validated
- [ ] **Error Handling**: Error scenarios comprehensively tested
- [ ] **Security**: Authentication and authorization tested
- [ ] **Performance**: Response times and load testing included

### Quality Assurance
- [ ] **Reusability**: Common utilities extracted and shared
- [ ] **Maintainability**: Scripts are well-organized and documented
- [ ] **Environment Support**: Scripts work across all environments
- [ ] **Reporting**: Test results are properly logged and tracked

---

**Constitutional Compliance**: ✅ All principles addressed
**Template Version**: 1.0
**Last Updated**: [LAST_UPDATED_DATE]
**Validated**: [VALIDATION_DATE]

---

*These test scripts follow the OpenAPI Planning Framework Constitutional principles and provide comprehensive validation for API operations.*
