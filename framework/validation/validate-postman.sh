#!/bin/bash

# Postman Test Validation Script
# Constitutional Compliance: This script follows Postman Integration & Validation principles

set -e

# Script configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FRAMEWORK_ROOT="$(dirname "$SCRIPT_DIR")"
VALIDATION_LOG="$SCRIPT_DIR/postman-validation.log"
EXIT_CODE=0

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging function
log() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$VALIDATION_LOG"
}

# Error function
error() {
    log "${RED}ERROR: $1${NC}"
    EXIT_CODE=1
}

# Warning function
warn() {
    log "${YELLOW}WARNING: $1${NC}"
}

# Success function
success() {
    log "${GREEN}SUCCESS: $1${NC}"
}

# Info function
info() {
    log "${BLUE}INFO: $1${NC}"
}

# Constitutional compliance check for Postman collections
check_constitutional_compliance() {
    info "Checking Constitutional Compliance for Postman collections..."
    
    local collection_file="$1"
    local compliance_score=0
    local total_checks=5
    
    # Principle 2: Postman Integration & Validation
    if grep -q "\"schema\".*\"postman\"" "$collection_file"; then
        success "✓ Valid Postman collection format detected"
        ((compliance_score++))
    else
        error "✗ Invalid Postman collection format"
        return 1
    fi
    
    # Check for test scripts
    if grep -q "\"test\":" "$collection_file" || grep -q "\"script\":" "$collection_file"; then
        success "✓ Test scripts found in collection"
        ((compliance_score++))
    else
        error "✗ No test scripts found - violates testing requirements"
    fi
    
    # Check for environment variables
    if grep -q "{{" "$collection_file" && grep -q "}}" "$collection_file"; then
        success "✓ Environment variables utilized"
        ((compliance_score++))
    else
        warn "⚠ No environment variables found - may reduce portability"
    fi
    
    # Check for proper request organization
    if grep -q "\"item\":" "$collection_file"; then
        local folder_count=$(grep -c "\"name\":" "$collection_file" || echo "0")
        if [ "$folder_count" -gt 5 ]; then
            success "✓ Organized collection structure with multiple items"
            ((compliance_score++))
        else
            warn "⚠ Limited collection organization - consider using folders"
        fi
    else
        error "✗ No collection items found"
    fi
    
    # Check for authentication configuration
    if grep -q "\"auth\":" "$collection_file" || grep -q "\"authorization\":" "$collection_file"; then
        success "✓ Authentication configuration found"
        ((compliance_score++))
    else
        warn "⚠ No authentication configuration found"
    fi
    
    local compliance_percentage=$((compliance_score * 100 / total_checks))
    info "Constitutional Compliance Score: $compliance_score/$total_checks ($compliance_percentage%)"
    
    if [ $compliance_percentage -lt 80 ]; then
        error "Constitutional compliance below 80% threshold"
        return 1
    fi
    
    return 0
}

# Validate Postman collection JSON structure
validate_collection_structure() {
    local collection_file="$1"
    info "Validating Postman collection structure for: $collection_file"
    
    # Validate JSON syntax
    if command -v python3 &> /dev/null; then
        if python3 -c "
import json
import sys

try:
    with open('$collection_file', 'r') as f:
        data = json.load(f)
    print('Valid JSON syntax')
    
    # Check required fields
    required_fields = ['info', 'item']
    for field in required_fields:
        if field not in data:
            print(f'Missing required field: {field}')
            sys.exit(1)
        else:
            print(f'Required field found: {field}')
    
    # Check info section
    if 'info' in data:
        info_required = ['name', 'schema']
        for field in info_required:
            if field not in data['info']:
                print(f'Missing required info field: {field}')
                sys.exit(1)
            else:
                print(f'Required info field found: {field}')
    
except json.JSONDecodeError as e:
    print(f'Invalid JSON syntax: {e}')
    sys.exit(1)
except Exception as e:
    print(f'Error reading file: {e}')
    sys.exit(1)
" 2>&1 | tee -a "$VALIDATION_LOG"; then
            success "Postman collection structure validation passed"
            return 0
        else
            error "Postman collection structure validation failed"
            return 1
        fi
    else
        error "Python3 not available for JSON validation"
        return 1
    fi
}

# Validate test scripts in collection
validate_test_scripts() {
    local collection_file="$1"
    info "Validating test scripts in collection"
    
    # Check for various types of test scripts
    local test_patterns=(
        "pm.test"
        "pm.expect"
        "tests\["
        "pm.response"
        "pm.environment"
        "pm.globals"
    )
    
    local tests_found=0
    for pattern in "${test_patterns[@]}"; do
        if grep -q "$pattern" "$collection_file"; then
            success "✓ Test pattern found: $pattern"
            ((tests_found++))
        fi
    done
    
    if [ $tests_found -eq 0 ]; then
        error "✗ No test scripts found in collection"
        return 1
    elif [ $tests_found -lt 3 ]; then
        warn "⚠ Limited test coverage - only $tests_found test patterns found"
    else
        success "✓ Good test coverage with $tests_found different test patterns"
    fi
    
    # Check for common test validations
    local validation_patterns=(
        "status.*200"
        "status.*201"
        "status.*400"
        "status.*401"
        "status.*404"
        "status.*500"
        "responseTime"
        "json"
        "header"
    )
    
    local validations_found=0
    for pattern in "${validation_patterns[@]}"; do
        if grep -q "$pattern" "$collection_file"; then
            success "✓ Validation pattern found: $pattern"
            ((validations_found++))
        fi
    done
    
    info "Found $validations_found validation patterns"
}

# Validate request structure
validate_requests() {
    local collection_file="$1"
    info "Validating request structure in collection"
    
    # Check for HTTP methods
    local http_methods=("GET" "POST" "PUT" "DELETE" "PATCH")
    local methods_found=0
    
    for method in "${http_methods[@]}"; do
        if grep -q "\"method\".*\"$method\"" "$collection_file"; then
            success "✓ HTTP method found: $method"
            ((methods_found++))
        fi
    done
    
    if [ $methods_found -eq 0 ]; then
        error "✗ No HTTP methods found in requests"
        return 1
    fi
    
    info "Found $methods_found different HTTP methods"
    
    # Check for request headers
    if grep -q "\"header\":" "$collection_file"; then
        success "✓ Request headers configured"
    else
        warn "⚠ No request headers found"
    fi
    
    # Check for request body
    if grep -q "\"body\":" "$collection_file"; then
        success "✓ Request body configurations found"
    else
        warn "⚠ No request body configurations found"
    fi
    
    # Check for URL structure
    if grep -q "\"raw\":" "$collection_file" && grep -q "{{" "$collection_file"; then
        success "✓ Parameterized URLs found"
    else
        warn "⚠ URLs may not be properly parameterized"
    fi
}

# Validate environment usage
validate_environment_usage() {
    local collection_file="$1"
    info "Validating environment variable usage"
    
    # Extract environment variables
    local env_vars=$(grep -o "{{[^}]*}}" "$collection_file" | sort | uniq | wc -l)
    
    if [ "$env_vars" -gt 0 ]; then
        success "✓ Found $env_vars unique environment variables"
        
        # List common environment variables
        local common_vars=("baseUrl" "apiKey" "token" "userId" "host" "port")
        for var in "${common_vars[@]}"; do
            if grep -q "{{$var}}" "$collection_file"; then
                success "✓ Standard environment variable found: $var"
            fi
        done
    else
        warn "⚠ No environment variables found - collection may not be portable"
    fi
    
    # Check for environment setup scripts
    if grep -q "pm.environment.set" "$collection_file"; then
        success "✓ Environment variable setup scripts found"
    else
        warn "⚠ No environment setup scripts found"
    fi
    
    # Check for global variable usage
    if grep -q "pm.globals" "$collection_file"; then
        success "✓ Global variable usage found"
    else
        warn "⚠ No global variable usage found"
    fi
}

# Validate authentication configuration
validate_authentication() {
    local collection_file="$1"
    info "Validating authentication configuration"
    
    # Check for collection-level auth
    if grep -q "\"auth\":" "$collection_file"; then
        success "✓ Collection-level authentication configured"
        
        # Check auth types
        local auth_types=("bearer" "basic" "apikey" "oauth2")
        for auth_type in "${auth_types[@]}"; do
            if grep -q "\"type\".*\"$auth_type\"" "$collection_file"; then
                success "✓ Authentication type found: $auth_type"
            fi
        done
    else
        warn "⚠ No collection-level authentication found"
    fi
    
    # Check for request-level auth
    if grep -q "\"authorization\":" "$collection_file"; then
        success "✓ Request-level authentication found"
    else
        warn "⚠ No request-level authentication found"
    fi
    
    # Check for auth-related environment variables
    local auth_vars=("token" "apiKey" "username" "password" "clientId" "clientSecret")
    for var in "${auth_vars[@]}"; do
        if grep -q "{{$var}}" "$collection_file"; then
            success "✓ Authentication variable found: $var"
        fi
    done
}

# Validate collection organization
validate_organization() {
    local collection_file="$1"
    info "Validating collection organization"
    
    # Check for folders
    if grep -q "\"item\":" "$collection_file"; then
        local total_items=$(grep -c "\"name\":" "$collection_file" || echo "0")
        local folder_items=$(python3 -c "
import json
import sys

try:
    with open('$collection_file', 'r') as f:
        data = json.load(f)
    
    def count_folders(items):
        folder_count = 0
        for item in items:
            if 'item' in item:  # This is a folder
                folder_count += 1
                folder_count += count_folders(item['item'])
        return folder_count
    
    if 'item' in data:
        folders = count_folders(data['item'])
        print(folders)
    else:
        print(0)
        
except Exception as e:
    print(0)
" 2>/dev/null || echo "0")
        
        if [ "$folder_items" -gt 0 ]; then
            success "✓ Collection uses folder organization ($folder_items folders)"
        else
            warn "⚠ Collection not organized with folders"
        fi
        
        info "Total items in collection: $total_items"
    else
        error "✗ No items found in collection"
    fi
    
    # Check for naming conventions
    if grep -q "\"name\":" "$collection_file"; then
        success "✓ Named items found in collection"
    else
        error "✗ Items missing names"
    fi
    
    # Check for descriptions
    if grep -q "\"description\":" "$collection_file"; then
        success "✓ Descriptions found in collection"
    else
        warn "⚠ No descriptions found - consider adding documentation"
    fi
}

# Run Newman tests if available
run_newman_tests() {
    local collection_file="$1"
    local environment_file="$2"
    
    if ! command -v newman &> /dev/null; then
        warn "Newman not installed - skipping test execution"
        return 0
    fi
    
    info "Running Newman tests"
    
    local newman_cmd="newman run $collection_file"
    
    if [ -n "$environment_file" ] && [ -f "$environment_file" ]; then
        newman_cmd="$newman_cmd -e $environment_file"
        info "Using environment file: $environment_file"
    fi
    
    # Add reporters
    newman_cmd="$newman_cmd --reporters cli,json --reporter-json-export $SCRIPT_DIR/newman-results.json"
    
    if eval "$newman_cmd" 2>&1 | tee -a "$VALIDATION_LOG"; then
        success "Newman tests completed successfully"
        
        # Parse results if available
        if [ -f "$SCRIPT_DIR/newman-results.json" ]; then
            local passed=$(python3 -c "
import json
try:
    with open('$SCRIPT_DIR/newman-results.json', 'r') as f:
        data = json.load(f)
    print(data.get('run', {}).get('stats', {}).get('assertions', {}).get('total', 0))
except:
    print(0)
" 2>/dev/null || echo "0")
            
            info "Newman test results: $passed assertions executed"
        fi
        
        return 0
    else
        error "Newman tests failed"
        return 1
    fi
}

# Generate validation report
generate_report() {
    local collection_file="$1"
    local report_file="$SCRIPT_DIR/postman-validation-report.md"
    
    info "Generating validation report: $report_file"
    
    cat > "$report_file" << EOF
# Postman Collection Validation Report

**Constitutional Compliance**: This report follows Postman Integration & Validation principles.

## Validation Summary

- **Collection File**: $collection_file
- **Validation Date**: $(date)
- **Validation Script**: $0
- **Overall Status**: $([ $EXIT_CODE -eq 0 ] && echo "✅ PASSED" || echo "❌ FAILED")

## Validation Results

### Constitutional Compliance
$(grep -A 10 "Constitutional Compliance Score" "$VALIDATION_LOG" | tail -n +2)

### Collection Structure
$(grep -A 5 "collection structure validation" "$VALIDATION_LOG" | tail -n +2)

### Test Scripts Validation
$(grep "Test pattern" "$VALIDATION_LOG")
$(grep "Validation pattern" "$VALIDATION_LOG")

### Request Structure
$(grep "HTTP method found" "$VALIDATION_LOG")
$(grep "Request" "$VALIDATION_LOG" | grep -E "(headers|body|URLs)")

### Environment Variables
$(grep -A 5 "environment variables" "$VALIDATION_LOG")

### Authentication Configuration
$(grep "Authentication" "$VALIDATION_LOG")

### Collection Organization
$(grep -A 5 "folder organization" "$VALIDATION_LOG")

### Newman Test Results
$(grep -A 10 "Newman tests" "$VALIDATION_LOG" | grep -E "(completed|failed|assertions)")

## Detailed Log

\`\`\`
$(cat "$VALIDATION_LOG")
\`\`\`

## Recommendations

### Immediate Actions Required
$(grep "ERROR:" "$VALIDATION_LOG" | sed 's/.*ERROR: /- /')

### Recommended Improvements
$(grep "WARNING:" "$VALIDATION_LOG" | sed 's/.*WARNING: /- /')

## Best Practices Checklist

- [ ] Collection uses proper folder organization
- [ ] All requests have comprehensive test scripts
- [ ] Environment variables are used for configuration
- [ ] Authentication is properly configured
- [ ] Error scenarios are tested
- [ ] Response validation is comprehensive
- [ ] Performance tests are included
- [ ] Documentation is complete

## Constitutional Compliance Status

- ✅ **Postman Integration**: $([ $EXIT_CODE -eq 0 ] && echo "COMPLIANT" || echo "NON-COMPLIANT")
- ✅ **Documentation Standards**: Validation report generated
- ✅ **Structured Planning**: Systematic validation performed
- ✅ **Quality Assurance**: Comprehensive checks completed

---

*Report generated by OpenAPI Planning Framework validation tools*
EOF

    success "Validation report generated: $report_file"
}

# Main validation function
validate_postman_collection() {
    local collection_file="$1"
    local environment_file="$2"
    
    if [ ! -f "$collection_file" ]; then
        error "Postman collection file not found: $collection_file"
        return 1
    fi
    
    info "Starting Postman collection validation for: $collection_file"
    echo "" > "$VALIDATION_LOG"  # Clear log file
    
    # Run all validation checks
    validate_collection_structure "$collection_file" || true
    validate_test_scripts "$collection_file" || true
    validate_requests "$collection_file" || true
    validate_environment_usage "$collection_file" || true
    validate_authentication "$collection_file" || true
    validate_organization "$collection_file" || true
    check_constitutional_compliance "$collection_file" || true
    
    # Run Newman tests if requested
    if [ -n "$RUN_TESTS" ] && [ "$RUN_TESTS" = "true" ]; then
        run_newman_tests "$collection_file" "$environment_file" || true
    fi
    
    # Generate report
    generate_report "$collection_file"
    
    return $EXIT_CODE
}

# Help function
show_help() {
    cat << EOF
Postman Collection Validation Script

USAGE:
    $0 [OPTIONS] <collection-file> [environment-file]

OPTIONS:
    -h, --help          Show this help message
    -v, --verbose       Enable verbose output
    -t, --run-tests     Run Newman tests
    -r, --report-only   Generate report without validation
    -c, --config FILE   Use custom configuration file

EXAMPLES:
    $0 api-collection.json
    $0 -t api-collection.json environment.json
    $0 --verbose --run-tests collection.json env.json

CONSTITUTIONAL COMPLIANCE:
This script validates Postman collections against the framework's
constitutional principles, with emphasis on Postman Integration & Validation.

The validation includes:
- Collection structure and syntax validation
- Test script coverage and quality
- Environment variable usage
- Authentication configuration
- Request organization and naming
- Newman test execution (optional)
- Constitutional compliance scoring
- Detailed reporting with recommendations

REQUIREMENTS:
- Python3 (for JSON validation)
- Newman (optional, for test execution)

EXIT CODES:
    0 - All validations passed
    1 - One or more validations failed
    2 - Invalid arguments or file not found

EOF
}

# Parse command line arguments
VERBOSE=false
RUN_TESTS=false
REPORT_ONLY=false
CONFIG_FILE=""

while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            show_help
            exit 0
            ;;
        -v|--verbose)
            VERBOSE=true
            shift
            ;;
        -t|--run-tests)
            RUN_TESTS=true
            shift
            ;;
        -r|--report-only)
            REPORT_ONLY=true
            shift
            ;;
        -c|--config)
            CONFIG_FILE="$2"
            shift 2
            ;;
        -*)
            error "Unknown option: $1"
            show_help
            exit 2
            ;;
        *)
            if [ -z "$COLLECTION_FILE" ]; then
                COLLECTION_FILE="$1"
            elif [ -z "$ENVIRONMENT_FILE" ]; then
                ENVIRONMENT_FILE="$1"
            else
                error "Too many arguments"
                exit 2
            fi
            shift
            ;;
    esac
done

# Load configuration if provided
if [ -n "$CONFIG_FILE" ] && [ -f "$CONFIG_FILE" ]; then
    info "Loading configuration from: $CONFIG_FILE"
    source "$CONFIG_FILE"
fi

# Validate arguments
if [ -z "$COLLECTION_FILE" ]; then
    error "Postman collection file is required"
    show_help
    exit 2
fi

# Main execution
info "OpenAPI Planning Framework - Postman Validation Script"
info "Constitutional Compliance: Postman Integration & Validation"
info "============================================================"

if [ "$REPORT_ONLY" = true ]; then
    info "Report-only mode: generating report from existing log"
    if [ -f "$VALIDATION_LOG" ]; then
        generate_report "$COLLECTION_FILE"
    else
        error "No validation log found. Run validation first."
        exit 1
    fi
else
    validate_postman_collection "$COLLECTION_FILE" "$ENVIRONMENT_FILE"
fi

# Final status
if [ $EXIT_CODE -eq 0 ]; then
    success "Postman collection validation completed successfully"
    info "Constitutional compliance: ✅ PASSED"
else
    error "Postman collection validation failed"
    error "Constitutional compliance: ❌ FAILED"
fi

exit $EXIT_CODE
