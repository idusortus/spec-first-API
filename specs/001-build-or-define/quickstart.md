# Quickstart: OpenAPI Planning Framework

**Purpose**: Step-by-step guide to validate the framework through a complete planning workflow.

## Prerequisites

Before starting, ensure you have:
- [ ] Text editor (VS Code, Sublime, or similar)
- [ ] Postman application installed and account created
- [ ] Git repository access for version control
- [ ] Basic familiarity with YAML/JSON formats

## Scenario: E-commerce Product API

We'll plan a simple e-commerce API with three functional areas:
- **Products**: Browse and search product catalog
- **Orders**: Create and manage customer orders  
- **Users**: User authentication and profile management

**Expected Duration**: 2-3 hours for complete workflow

## Phase 1: Planning & Requirements (30 minutes)

### Step 1.1: Create API Planning Canvas
1. Copy `framework/templates/api-planning-canvas.md` to your project
2. Fill out the following sections:

**Business Requirements**:
- Enable customers to browse products and place orders
- Support mobile app and web frontend
- Handle 1000 concurrent users during peak traffic

**User Personas**:
- Mobile app developers (iOS/Android teams)
- Web frontend developers (React team)
- AI agents for automated testing and integration

**Success Criteria**:
- API specification complete in 2 days
- All endpoints testable via Postman
- Implementation teams can start development immediately

### Step 1.2: Define Functional Areas
Identify the three main business domains:
- **Products** (catalog browsing, search, product details)
- **Orders** (cart management, checkout, order tracking)
- **Users** (registration, authentication, profile management)

### Step 1.3: Stakeholder Alignment
Document key stakeholders and their concerns:
- **Product Manager**: Feature completeness, user experience
- **Technical Lead**: Architecture consistency, performance requirements
- **Frontend Teams**: Ease of integration, clear error handling
- **Operations**: Monitoring, deployment, scalability

**Validation**: Planning canvas is complete with clear business context ✓

## Phase 2: OpenAPI Specification Development (45 minutes)

### Step 2.1: Initialize OpenAPI Specification
1. Copy `framework/templates/openapi-template.yaml` to your project
2. Update info section:
```yaml
info:
  title: E-commerce Product API
  version: 1.0.0
  description: API for product browsing, order management, and user accounts
  x-business-purpose: Enable e-commerce operations for mobile and web applications
  x-user-personas: [Mobile developers, Web developers, AI agents]
```

### Step 2.2: Define Core Schemas
Add schemas for main entities:
```yaml
components:
  schemas:
    Product:
      type: object
      required: [id, name, price]
      properties:
        id: {type: string, example: "prod-123"}
        name: {type: string, example: "Wireless Headphones"}
        price: {type: number, example: 99.99}
        description: {type: string}
        category: {type: string, example: "Electronics"}
        inStock: {type: boolean, example: true}
    
    Order:
      type: object
      required: [id, userId, items, total]
      properties:
        id: {type: string, example: "order-456"}
        userId: {type: string, example: "user-789"}
        items: {type: array, items: {$ref: '#/components/schemas/OrderItem'}}
        total: {type: number, example: 199.98}
        status: {type: string, enum: [pending, confirmed, shipped, delivered]}
```

### Step 2.3: Define API Endpoints
Add endpoints for each functional area:

**Products Endpoints**:
- `GET /products` - List products with filtering
- `GET /products/{id}` - Get product details
- `GET /products/search` - Search products

**Orders Endpoints**:
- `POST /orders` - Create new order
- `GET /orders/{id}` - Get order details
- `PUT /orders/{id}/status` - Update order status

**Users Endpoints**:
- `POST /users/register` - User registration
- `POST /users/login` - User authentication
- `GET /users/{id}/profile` - Get user profile

### Step 2.4: Add Examples and Business Context
For each endpoint, include:
- Realistic request/response examples
- Error response examples (400, 401, 404, 500)
- Business rules in descriptions
- Integration guidance for consuming teams

**Validation**: OpenAPI specification passes basic validation ✓

## Phase 3: Postman Collection Generation (30 minutes)

### Step 3.1: Generate Base Collection
1. Copy `framework/templates/postman-collection-template.json`
2. Import your OpenAPI specification into Postman
3. Organize into functional area folders:
```
E-commerce API (Parent Collection)
├── Products/
│   ├── GET List Products
│   ├── GET Product Details
│   └── GET Search Products
├── Orders/
│   ├── POST Create Order
│   ├── GET Order Details
│   └── PUT Update Order Status
└── Users/
    ├── POST Register User
    ├── POST Login User
    └── GET User Profile
```

### Step 3.2: Add Environment Configurations
Create three environments using templates:

**Development Environment**:
```json
{
  "name": "Development",
  "values": [
    {"key": "baseUrl", "value": "https://api-dev.example.com"},
    {"key": "apiKey", "value": "{{DEV_API_KEY}}"},
    {"key": "timeout", "value": "5000"}
  ]
}
```

**Staging Environment**:
```json
{
  "name": "Staging", 
  "values": [
    {"key": "baseUrl", "value": "https://api-staging.example.com"},
    {"key": "apiKey", "value": "{{STAGING_API_KEY}}"},
    {"key": "timeout", "value": "3000"}
  ]
}
```

### Step 3.3: Add Automated Tests
For each request, add test scripts:

**Status Code Tests**:
```javascript
pm.test("Status code is 200", function () {
    pm.response.to.have.status(200);
});
```

**Response Schema Tests**:
```javascript
pm.test("Response matches schema", function () {
    const responseJson = pm.response.json();
    pm.expect(responseJson).to.have.property('id');
    pm.expect(responseJson).to.have.property('name');
    pm.expect(responseJson.price).to.be.a('number');
});
```

**Business Rule Tests**:
```javascript
pm.test("Product price is positive", function () {
    const responseJson = pm.response.json();
    pm.expect(responseJson.price).to.be.above(0);
});
```

**Validation**: Postman collection executes successfully with all tests passing ✓

## Phase 4: Validation & Review (30 minutes)

### Step 4.1: OpenAPI Validation
Run validation checklist:
- [ ] Valid YAML syntax and OpenAPI 3.1 compliance
- [ ] All endpoints have working examples
- [ ] Error responses documented for each endpoint
- [ ] Business context fields populated
- [ ] Consistent naming conventions used

### Step 4.2: Postman Collection Validation
Verify collection quality:
- [ ] All OpenAPI endpoints represented in collection
- [ ] Tests cover status codes and response schemas
- [ ] Environment variables properly configured
- [ ] Collection executes end-to-end successfully
- [ ] Hierarchical organization by functional areas

### Step 4.3: Constitution Compliance Check
Verify alignment with framework principles:
- [ ] **OpenAPI-First**: Specification created before any implementation
- [ ] **Postman Integration**: Collections generated with comprehensive tests
- [ ] **Structured Planning**: Planning canvas and decision documentation complete
- [ ] **Documentation Standards**: Business context and examples included
- [ ] **Version Control**: All artifacts version controlled with meaningful commits

### Step 4.4: Stakeholder Review Simulation
Review artifacts as different stakeholders:

**As Product Manager**:
- Can I understand what the API does without technical knowledge?
- Are business requirements clearly reflected in the specification?
- Do the examples demonstrate real-world usage scenarios?

**As Frontend Developer**:
- Are the request/response formats clear and complete?
- Is error handling well-documented?
- Can I start integration work immediately?

**As Operations Engineer**:
- Are monitoring and health check endpoints included?
- Is authentication and authorization clearly specified?
- Are performance expectations documented?

**Validation**: All stakeholder concerns addressed in documentation ✓

## Phase 5: Framework Validation (15 minutes)

### Step 5.1: Measure Framework Effectiveness
Assess the planning process:
- **Time to Complete**: Did it take 2-3 hours as estimated?
- **Completeness**: Are all functional requirements covered?
- **Clarity**: Can implementation teams start work immediately?
- **Quality**: Do Postman tests provide confidence in specification accuracy?

### Step 5.2: Identify Improvements
Document any challenges or gaps:
- Which templates needed customization?
- Where did the workflow feel unclear or inefficient?
- What additional guidance would be helpful?
- Which validation steps caught potential issues?

### Step 5.3: Success Criteria Validation
Confirm framework objectives met:
- [x] **Technology Agnostic**: Specification can be implemented in any language/framework
- [x] **AI/Human Compatible**: Documentation serves both audiences effectively  
- [x] **Postman Integrated**: Complete collections with automated testing
- [x] **Constitution Aligned**: All principles followed throughout process
- [x] **Stakeholder Friendly**: Non-technical stakeholders can review and approve

## Expected Outcomes

After completing this quickstart, you should have:

### Deliverables Created
- Complete OpenAPI 3.1 specification (15-20 endpoints)
- Hierarchical Postman collection with automated tests
- Environment configurations for DEV/STAGING/PROD
- Planning documentation with business context
- Design decision log with rationale
- Stakeholder review evidence

### Skills Demonstrated
- Systematic API planning following constitution principles
- OpenAPI specification development with business context
- Postman collection organization and test automation
- Cross-functional stakeholder communication
- Quality validation and compliance checking

### Framework Validation
- End-to-end workflow completeness verified
- Template usability and effectiveness confirmed
- Integration between components validated
- Constitution principle compliance demonstrated

## Next Steps

With framework validation complete:
1. **Refine Templates**: Update based on lessons learned
2. **Enhance Documentation**: Add guidance for identified gaps
3. **Scale Testing**: Try framework with larger, more complex APIs
4. **Tool Integration**: Explore automation opportunities for repetitive tasks
5. **Team Training**: Develop training materials for broader adoption

**Success Metrics**: Framework enables teams to create complete, validated API specifications in 1-2 days vs. traditional approaches taking 1-2 weeks.
