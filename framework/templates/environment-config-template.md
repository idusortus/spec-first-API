# Environment Configuration Template

**Constitutional Compliance**: This configuration follows Postman Integration & Validation principles for multi-environment support.

---

## Postman Environment Templates

### Development Environment
```json
{
  "id": "[DEV_ENVIRONMENT_ID]",
  "name": "[API_NAME] - Development",
  "values": [
    {
      "key": "environment",
      "value": "development",
      "type": "default",
      "enabled": true,
      "description": "Current environment identifier"
    },
    {
      "key": "base_url",
      "value": "https://dev-api.example.com/v1",
      "type": "default",
      "enabled": true,
      "description": "Base URL for the development API"
    },
    {
      "key": "api_key",
      "value": "[DEV_API_KEY]",
      "type": "secret",
      "enabled": true,
      "description": "API key for development environment (keep secret)"
    },
    {
      "key": "bearer_token",
      "value": "[DEV_BEARER_TOKEN]",
      "type": "secret",
      "enabled": true,
      "description": "JWT Bearer token for development (keep secret)"
    },
    {
      "key": "client_id",
      "value": "[DEV_CLIENT_ID]",
      "type": "default",
      "enabled": true,
      "description": "OAuth2 client ID for development"
    },
    {
      "key": "client_secret",
      "value": "[DEV_CLIENT_SECRET]",
      "type": "secret",
      "enabled": true,
      "description": "OAuth2 client secret for development (keep secret)"
    },
    {
      "key": "username",
      "value": "[DEV_TEST_USERNAME]",
      "type": "default",
      "enabled": true,
      "description": "Test username for development"
    },
    {
      "key": "password",
      "value": "[DEV_TEST_PASSWORD]",
      "type": "secret",
      "enabled": true,
      "description": "Test password for development (keep secret)"
    },
    {
      "key": "timeout",
      "value": "10000",
      "type": "default",
      "enabled": true,
      "description": "Request timeout in milliseconds"
    },
    {
      "key": "max_response_time",
      "value": "5000",
      "type": "default",
      "enabled": true,
      "description": "Maximum acceptable response time in milliseconds"
    },
    {
      "key": "max_avg_response_time",
      "value": "2000",
      "type": "default",
      "enabled": true,
      "description": "Maximum acceptable average response time for load tests"
    },
    {
      "key": "debug_logging",
      "value": "true",
      "type": "default",
      "enabled": true,
      "description": "Enable detailed logging for debugging"
    },
    {
      "key": "test_prefix",
      "value": "dev-test-",
      "type": "default",
      "enabled": true,
      "description": "Prefix for test data to avoid conflicts"
    },
    {
      "key": "database_url",
      "value": "[DEV_DATABASE_URL]",
      "type": "secret",
      "enabled": true,
      "description": "Database connection URL for development (keep secret)"
    },
    {
      "key": "redis_url",
      "value": "[DEV_REDIS_URL]",
      "type": "secret",
      "enabled": true,
      "description": "Redis connection URL for development (keep secret)"
    },
    {
      "key": "external_api_key",
      "value": "[DEV_EXTERNAL_API_KEY]",
      "type": "secret",
      "enabled": true,
      "description": "External service API key for development (keep secret)"
    },
    {
      "key": "webhook_url",
      "value": "https://webhook.site/[DEV_WEBHOOK_ID]",
      "type": "default",
      "enabled": true,
      "description": "Webhook URL for testing callbacks"
    }
  ],
  "_postman_variable_scope": "environment",
  "_postman_exported_at": "[EXPORT_TIMESTAMP]",
  "_postman_exported_using": "Postman/[POSTMAN_VERSION]"
}
```

### Staging Environment
```json
{
  "id": "[STAGING_ENVIRONMENT_ID]",
  "name": "[API_NAME] - Staging",
  "values": [
    {
      "key": "environment",
      "value": "staging",
      "type": "default",
      "enabled": true,
      "description": "Current environment identifier"
    },
    {
      "key": "base_url",
      "value": "https://staging-api.example.com/v1",
      "type": "default",
      "enabled": true,
      "description": "Base URL for the staging API"
    },
    {
      "key": "api_key",
      "value": "[STAGING_API_KEY]",
      "type": "secret",
      "enabled": true,
      "description": "API key for staging environment (keep secret)"
    },
    {
      "key": "bearer_token",
      "value": "[STAGING_BEARER_TOKEN]",
      "type": "secret",
      "enabled": true,
      "description": "JWT Bearer token for staging (keep secret)"
    },
    {
      "key": "client_id",
      "value": "[STAGING_CLIENT_ID]",
      "type": "default",
      "enabled": true,
      "description": "OAuth2 client ID for staging"
    },
    {
      "key": "client_secret",
      "value": "[STAGING_CLIENT_SECRET]",
      "type": "secret",
      "enabled": true,
      "description": "OAuth2 client secret for staging (keep secret)"
    },
    {
      "key": "username",
      "value": "[STAGING_TEST_USERNAME]",
      "type": "default",
      "enabled": true,
      "description": "Test username for staging"
    },
    {
      "key": "password",
      "value": "[STAGING_TEST_PASSWORD]",
      "type": "secret",
      "enabled": true,
      "description": "Test password for staging (keep secret)"
    },
    {
      "key": "timeout",
      "value": "8000",
      "type": "default",
      "enabled": true,
      "description": "Request timeout in milliseconds"
    },
    {
      "key": "max_response_time",
      "value": "3000",
      "type": "default",
      "enabled": true,
      "description": "Maximum acceptable response time in milliseconds"
    },
    {
      "key": "max_avg_response_time",
      "value": "1500",
      "type": "default",
      "enabled": true,
      "description": "Maximum acceptable average response time for load tests"
    },
    {
      "key": "debug_logging",
      "value": "false",
      "type": "default",
      "enabled": true,
      "description": "Enable detailed logging for debugging"
    },
    {
      "key": "test_prefix",
      "value": "staging-test-",
      "type": "default",
      "enabled": true,
      "description": "Prefix for test data to avoid conflicts"
    },
    {
      "key": "database_url",
      "value": "[STAGING_DATABASE_URL]",
      "type": "secret",
      "enabled": true,
      "description": "Database connection URL for staging (keep secret)"
    },
    {
      "key": "redis_url",
      "value": "[STAGING_REDIS_URL]",
      "type": "secret",
      "enabled": true,
      "description": "Redis connection URL for staging (keep secret)"
    },
    {
      "key": "external_api_key",
      "value": "[STAGING_EXTERNAL_API_KEY]",
      "type": "secret",
      "enabled": true,
      "description": "External service API key for staging (keep secret)"
    },
    {
      "key": "webhook_url",
      "value": "https://webhook.site/[STAGING_WEBHOOK_ID]",
      "type": "default",
      "enabled": true,
      "description": "Webhook URL for testing callbacks"
    }
  ],
  "_postman_variable_scope": "environment",
  "_postman_exported_at": "[EXPORT_TIMESTAMP]",
  "_postman_exported_using": "Postman/[POSTMAN_VERSION]"
}
```

### Production Environment
```json
{
  "id": "[PRODUCTION_ENVIRONMENT_ID]",
  "name": "[API_NAME] - Production",
  "values": [
    {
      "key": "environment",
      "value": "production",
      "type": "default",
      "enabled": true,
      "description": "Current environment identifier"
    },
    {
      "key": "base_url",
      "value": "https://api.example.com/v1",
      "type": "default",
      "enabled": true,
      "description": "Base URL for the production API"
    },
    {
      "key": "api_key",
      "value": "[PRODUCTION_API_KEY]",
      "type": "secret",
      "enabled": true,
      "description": "API key for production environment (keep secret)"
    },
    {
      "key": "bearer_token",
      "value": "[PRODUCTION_BEARER_TOKEN]",
      "type": "secret",
      "enabled": true,
      "description": "JWT Bearer token for production (keep secret)"
    },
    {
      "key": "client_id",
      "value": "[PRODUCTION_CLIENT_ID]",
      "type": "default",
      "enabled": true,
      "description": "OAuth2 client ID for production"
    },
    {
      "key": "client_secret",
      "value": "[PRODUCTION_CLIENT_SECRET]",
      "type": "secret",
      "enabled": true,
      "description": "OAuth2 client secret for production (keep secret)"
    },
    {
      "key": "username",
      "value": "[PRODUCTION_TEST_USERNAME]",
      "type": "default",
      "enabled": true,
      "description": "Test username for production (read-only tests only)"
    },
    {
      "key": "password",
      "value": "[PRODUCTION_TEST_PASSWORD]",
      "type": "secret",
      "enabled": true,
      "description": "Test password for production (keep secret)"
    },
    {
      "key": "timeout",
      "value": "5000",
      "type": "default",
      "enabled": true,
      "description": "Request timeout in milliseconds"
    },
    {
      "key": "max_response_time",
      "value": "2000",
      "type": "default",
      "enabled": true,
      "description": "Maximum acceptable response time in milliseconds"
    },
    {
      "key": "max_avg_response_time",
      "value": "1000",
      "type": "default",
      "enabled": true,
      "description": "Maximum acceptable average response time for load tests"
    },
    {
      "key": "debug_logging",
      "value": "false",
      "type": "default",
      "enabled": true,
      "description": "Enable detailed logging for debugging"
    },
    {
      "key": "test_prefix",
      "value": "prod-safe-test-",
      "type": "default",
      "enabled": true,
      "description": "Prefix for test data to avoid conflicts"
    },
    {
      "key": "database_url",
      "value": "[PRODUCTION_DATABASE_URL]",
      "type": "secret",
      "enabled": true,
      "description": "Database connection URL for production (keep secret)"
    },
    {
      "key": "redis_url",
      "value": "[PRODUCTION_REDIS_URL]",
      "type": "secret",
      "enabled": true,
      "description": "Redis connection URL for production (keep secret)"
    },
    {
      "key": "external_api_key",
      "value": "[PRODUCTION_EXTERNAL_API_KEY]",
      "type": "secret",
      "enabled": true,
      "description": "External service API key for production (keep secret)"
    },
    {
      "key": "webhook_url",
      "value": "https://production-webhooks.example.com/api",
      "type": "default",
      "enabled": true,
      "description": "Production webhook URL"
    }
  ],
  "_postman_variable_scope": "environment",
  "_postman_exported_at": "[EXPORT_TIMESTAMP]",
  "_postman_exported_using": "Postman/[POSTMAN_VERSION]"
}
```

---

## Environment Management Scripts

### Environment Detection Script
```javascript
// Constitutional Compliance: Environment-aware testing

// Detect current environment
const currentEnv = pm.environment.get('environment') || 'unknown';
console.log('Current Environment:', currentEnv);

// Set environment-specific configurations
switch (currentEnv) {
    case 'development':
        pm.globals.set('max_response_time', pm.environment.get('max_response_time') || 10000);
        pm.globals.set('debug_logging', pm.environment.get('debug_logging') || 'true');
        pm.globals.set('strict_validation', 'false');
        break;
    
    case 'staging':
        pm.globals.set('max_response_time', pm.environment.get('max_response_time') || 5000);
        pm.globals.set('debug_logging', pm.environment.get('debug_logging') || 'false');
        pm.globals.set('strict_validation', 'true');
        break;
    
    case 'production':
        pm.globals.set('max_response_time', pm.environment.get('max_response_time') || 2000);
        pm.globals.set('debug_logging', 'false');
        pm.globals.set('strict_validation', 'true');
        pm.globals.set('read_only_mode', 'true');
        break;
    
    default:
        console.warn('Unknown environment detected, using default settings');
        pm.globals.set('max_response_time', 5000);
        pm.globals.set('debug_logging', 'false');
        pm.globals.set('strict_validation', 'true');
}

// Validate required environment variables
const requiredVars = ['base_url', 'api_key'];
const missingVars = [];

requiredVars.forEach(varName => {
    const value = pm.environment.get(varName);
    if (!value || value.startsWith('[') && value.endsWith(']')) {
        missingVars.push(varName);
    }
});

if (missingVars.length > 0) {
    console.error('Missing or unconfigured environment variables:', missingVars);
    pm.test('Environment configuration validation', function () {
        pm.expect(missingVars.length).to.equal(0, 
            `Missing variables: ${missingVars.join(', ')}`);
    });
}
```

### Environment Validation Script
```javascript
// Constitutional Compliance: Environment integrity validation

pm.test('Environment is properly configured', function () {
    const baseUrl = pm.environment.get('base_url');
    const apiKey = pm.environment.get('api_key');
    const environment = pm.environment.get('environment');
    
    // Validate base URL format
    pm.expect(baseUrl).to.match(/^https?:\/\/.+/);
    
    // Validate API key is not placeholder
    pm.expect(apiKey).to.not.match(/^\[.+\]$/);
    
    // Validate environment identifier
    pm.expect(environment).to.be.oneOf(['development', 'staging', 'production']);
});

pm.test('Security configurations are appropriate', function () {
    const environment = pm.environment.get('environment');
    const baseUrl = pm.environment.get('base_url');
    
    if (environment === 'production') {
        // Production must use HTTPS
        pm.expect(baseUrl).to.include('https://');
        
        // Production should not have debug logging
        pm.expect(pm.environment.get('debug_logging')).to.not.equal('true');
    }
});

// Environment-specific health check
pm.sendRequest({
    url: `${pm.environment.get('base_url')}/health`,
    method: 'GET',
    header: {
        'Accept': 'application/json'
    }
}, function (err, response) {
    pm.test('Environment health check passes', function () {
        pm.expect(err).to.be.null;
        pm.expect(response.code).to.equal(200);
    });
    
    if (!err && response.code === 200) {
        try {
            const healthData = response.json();
            console.log('Environment Health:', healthData);
        } catch (e) {
            console.log('Health check response is not JSON');
        }
    }
});
```

---

## Configuration Management

### Environment Setup Guide

#### 1. Development Environment Setup
```bash
# Development environment variables
ENVIRONMENT=development
BASE_URL=https://dev-api.example.com/v1
API_KEY=dev_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
BEARER_TOKEN=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
CLIENT_ID=dev_client_id
CLIENT_SECRET=dev_client_secret_value
USERNAME=dev_test_user
PASSWORD=dev_test_password
DATABASE_URL=postgresql://dev_user:dev_pass@dev-db:5432/dev_db
REDIS_URL=redis://dev-redis:6379/0
WEBHOOK_URL=https://webhook.site/dev-webhook-id
```

#### 2. Staging Environment Setup
```bash
# Staging environment variables
ENVIRONMENT=staging
BASE_URL=https://staging-api.example.com/v1
API_KEY=staging_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
BEARER_TOKEN=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
CLIENT_ID=staging_client_id
CLIENT_SECRET=staging_client_secret_value
USERNAME=staging_test_user
PASSWORD=staging_test_password
DATABASE_URL=postgresql://staging_user:staging_pass@staging-db:5432/staging_db
REDIS_URL=redis://staging-redis:6379/0
WEBHOOK_URL=https://webhook.site/staging-webhook-id
```

#### 3. Production Environment Setup
```bash
# Production environment variables (use secure secrets management)
ENVIRONMENT=production
BASE_URL=https://api.example.com/v1
API_KEY=prod_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
BEARER_TOKEN=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
CLIENT_ID=production_client_id
CLIENT_SECRET=production_client_secret_value
USERNAME=prod_readonly_user
PASSWORD=prod_readonly_password
DATABASE_URL=postgresql://prod_user:prod_pass@prod-db:5432/prod_db
REDIS_URL=redis://prod-redis:6379/0
WEBHOOK_URL=https://production-webhooks.example.com/api
```

### Security Best Practices

#### Environment Variable Security
- **Development**: Use test/dummy credentials, enable debug logging
- **Staging**: Use staging-specific credentials, production-like data
- **Production**: Use secure credential management, minimal logging

#### Credential Rotation
```javascript
// Script to check credential age and rotation needs
const credentialAge = {
    api_key: '[CREDENTIAL_CREATION_DATE]',
    bearer_token: '[TOKEN_EXPIRY_DATE]',
    client_secret: '[SECRET_CREATION_DATE]'
};

Object.keys(credentialAge).forEach(credential => {
    const creationDate = new Date(credentialAge[credential]);
    const daysSinceCreation = (Date.now() - creationDate.getTime()) / (1000 * 60 * 60 * 24);
    
    if (daysSinceCreation > 90) { // 90 days rotation policy
        console.warn(`Credential ${credential} is ${Math.floor(daysSinceCreation)} days old and may need rotation`);
    }
});
```

#### Access Control
```javascript
// Environment-based access control validation
const environment = pm.environment.get('environment');
const userRole = pm.environment.get('user_role') || 'viewer';

const allowedOperations = {
    development: ['read', 'write', 'delete'],
    staging: ['read', 'write'],
    production: ['read']
};

function isOperationAllowed(operation) {
    const allowed = allowedOperations[environment] || ['read'];
    return allowed.includes(operation);
}

// Store access control function
pm.globals.set('isOperationAllowed', isOperationAllowed.toString());
```

---

## Environment-Specific Test Data

### Development Test Data
```javascript
// Development-specific test data generation
const devTestData = {
    users: [
        {
            name: "Dev Test User 1",
            email: "dev-test-1@example.com",
            role: "admin"
        },
        {
            name: "Dev Test User 2", 
            email: "dev-test-2@example.com",
            role: "user"
        }
    ],
    products: [
        {
            name: "Dev Test Product A",
            price: 99.99,
            category: "electronics"
        },
        {
            name: "Dev Test Product B",
            price: 149.99,
            category: "books"
        }
    ]
};

pm.globals.set('devTestData', JSON.stringify(devTestData));
```

### Staging Test Data
```javascript
// Staging-specific test data (production-like)
const stagingTestData = {
    users: [
        {
            name: "Staging Test User",
            email: "staging-test@example.com",
            role: "tester"
        }
    ],
    products: [
        {
            name: "Staging Test Product",
            price: 29.99,
            category: "test"
        }
    ]
};

pm.globals.set('stagingTestData', JSON.stringify(stagingTestData));
```

### Production Test Data (Read-Only)
```javascript
// Production-safe test data (read-only operations)
const prodTestData = {
    // Only use existing IDs for read operations
    existingUserIds: [
        "12345678-1234-1234-1234-123456789012",
        "87654321-4321-4321-4321-210987654321"
    ],
    existingProductIds: [
        "abcdef12-1234-5678-9abc-def123456789",
        "fedcba98-8765-4321-9876-543210fedcba"
    ]
};

pm.globals.set('prodTestData', JSON.stringify(prodTestData));
```

---

## Monitoring and Alerting Configuration

### Environment Monitoring Setup
```javascript
// Environment-specific monitoring configuration
const monitoringConfig = {
    development: {
        alertThresholds: {
            responseTime: 10000,
            errorRate: 0.1,
            availability: 0.95
        },
        reportingInterval: 300000, // 5 minutes
        logLevel: 'debug'
    },
    staging: {
        alertThresholds: {
            responseTime: 5000,
            errorRate: 0.05,
            availability: 0.98
        },
        reportingInterval: 60000, // 1 minute
        logLevel: 'info'
    },
    production: {
        alertThresholds: {
            responseTime: 2000,
            errorRate: 0.01,
            availability: 0.999
        },
        reportingInterval: 30000, // 30 seconds
        logLevel: 'error'
    }
};

const currentEnv = pm.environment.get('environment');
const config = monitoringConfig[currentEnv] || monitoringConfig.staging;

pm.globals.set('monitoringConfig', JSON.stringify(config));
```

---

## Constitutional Compliance Checklist

### Environment Configuration Requirements
- [ ] **OpenAPI-First**: Environment URLs match OpenAPI server definitions
- [ ] **Postman Integration**: Complete environment setup for all test scenarios
- [ ] **Structured Planning**: Environment configuration documented and versioned
- [ ] **Version Control**: Environment templates stored in version control
- [ ] **Documentation Standards**: All variables documented with descriptions

### Security Requirements
- [ ] **Credential Management**: Secrets properly marked and secured
- [ ] **Access Control**: Environment-appropriate permissions configured
- [ ] **Audit Trail**: Environment changes tracked and logged
- [ ] **Rotation Policy**: Credential rotation schedule documented

### Testing Requirements
- [ ] **Multi-Environment**: Tests work across all environments
- [ ] **Data Isolation**: Test data properly scoped to environments
- [ ] **Performance Tuning**: Environment-specific performance targets
- [ ] **Monitoring Integration**: Health checks and alerting configured

---

## Customization Instructions

### Template Placeholders
Replace the following placeholders with your actual values:

#### Basic Configuration
- `[API_NAME]`: Your API name
- `[DEV_ENVIRONMENT_ID]`: Postman environment ID for development
- `[STAGING_ENVIRONMENT_ID]`: Postman environment ID for staging
- `[PRODUCTION_ENVIRONMENT_ID]`: Postman environment ID for production

#### Authentication Credentials
- `[*_API_KEY]`: Environment-specific API keys
- `[*_BEARER_TOKEN]`: Environment-specific JWT tokens
- `[*_CLIENT_ID]`: OAuth2 client IDs
- `[*_CLIENT_SECRET]`: OAuth2 client secrets
- `[*_TEST_USERNAME]`: Test usernames
- `[*_TEST_PASSWORD]`: Test passwords

#### Infrastructure URLs
- `[*_DATABASE_URL]`: Database connection strings
- `[*_REDIS_URL]`: Redis connection strings
- `[*_EXTERNAL_API_KEY]`: External service API keys
- `[*_WEBHOOK_ID]`: Webhook identifiers

#### Metadata
- `[EXPORT_TIMESTAMP]`: Environment export timestamp
- `[POSTMAN_VERSION]`: Postman version used

### Setup Process
1. Copy environment templates to your Postman workspace
2. Replace all placeholders with actual values
3. Configure secret management for sensitive variables
4. Test each environment configuration
5. Set up monitoring and alerting
6. Document environment-specific procedures

---

**Constitutional Compliance**: ✅ All principles addressed
**Template Version**: 1.0
**Last Updated**: [LAST_UPDATED_DATE]
**Security Review**: [SECURITY_REVIEW_DATE]

---

*These environment configurations follow the OpenAPI Planning Framework Constitutional principles and provide comprehensive multi-environment support for API testing and validation.*
