# Framework Management API Contracts

This directory contains API contracts for the OpenAPI Planning Framework management system.
Note: These are meta-contracts for managing the framework itself, not the APIs that teams will create using the framework.

## Contract Overview

The framework exposes functionality through file-based operations and template processing.
These contracts define the expected inputs, outputs, and validation requirements.

## Contract Categories

1. **Template Management** (`template-contracts.yaml`)
   - Template creation and validation
   - Template versioning and updates
   - Template composition and inheritance

2. **Specification Generation** (`specification-contracts.yaml`)
   - OpenAPI specification creation from templates
   - Business context integration
   - Validation and compliance checking

3. **Postman Integration** (`postman-contracts.yaml`)
   - Collection generation from OpenAPI specs
   - Test suite creation and execution
   - Environment configuration management

4. **Validation Services** (`validation-contracts.yaml`)
   - OpenAPI specification validation
   - Constitution compliance checking
   - Quality gate enforcement

5. **Workflow Management** (`workflow-contracts.yaml`)
   - Planning process orchestration
   - Stakeholder review coordination
   - Progress tracking and reporting
