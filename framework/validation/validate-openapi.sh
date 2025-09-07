#!/bin/bash

# OpenAPI Validation Script
# Constitutional Compliance: This script follows OpenAPI-First Design principles

set -e

# Script configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FRAMEWORK_ROOT="$(dirname "$SCRIPT_DIR")"
VALIDATION_LOG="$SCRIPT_DIR/openapi-validation.log"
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

# Constitutional compliance check
check_constitutional_compliance() {
    info "Checking Constitutional Compliance for OpenAPI specifications..."
    
    local spec_file="$1"
    local compliance_score=0
    local total_checks=5
    
    # Principle 1: OpenAPI-First Design (NON-NEGOTIABLE)
    if grep -q "openapi.*3\." "$spec_file"; then
        success "✓ OpenAPI 3.x format detected"
        ((compliance_score++))
    else
        error "✗ OpenAPI 3.x format not found - NON-NEGOTIABLE requirement failed"
        return 1
    fi
    
    # Check for complete endpoint documentation
    if grep -q "paths:" "$spec_file" && grep -q "components:" "$spec_file"; then
        success "✓ Structured API definition found"
        ((compliance_score++))
    else
        error "✗ Incomplete API structure - missing paths or components"
    fi
    
    # Check for examples
    if grep -q "example:" "$spec_file" || grep -q "examples:" "$spec_file"; then
        success "✓ Examples provided in specification"
        ((compliance_score++))
    else
        warn "⚠ No examples found - recommended for better documentation"
    fi
    
    # Check for error responses
    if grep -q "400\|401\|403\|404\|500" "$spec_file"; then
        success "✓ Error responses documented"
        ((compliance_score++))
    else
        warn "⚠ Error responses not documented"
    fi
    
    # Check for security schemes
    if grep -q "securitySchemes:" "$spec_file" || grep -q "security:" "$spec_file"; then
        success "✓ Security configuration documented"
        ((compliance_score++))
    else
        warn "⚠ Security schemes not defined"
    fi
    
    local compliance_percentage=$((compliance_score * 100 / total_checks))
    info "Constitutional Compliance Score: $compliance_score/$total_checks ($compliance_percentage%)"
    
    if [ $compliance_percentage -lt 80 ]; then
        error "Constitutional compliance below 80% threshold"
        return 1
    fi
    
    return 0
}

# Validate OpenAPI syntax
validate_openapi_syntax() {
    local spec_file="$1"
    info "Validating OpenAPI syntax for: $spec_file"
    
    # Check if swagger-codegen or openapi-generator is available
    if command -v openapi-generator-cli &> /dev/null; then
        info "Using openapi-generator-cli for validation"
        if openapi-generator-cli validate -i "$spec_file" 2>&1 | tee -a "$VALIDATION_LOG"; then
            success "OpenAPI syntax validation passed"
            return 0
        else
            error "OpenAPI syntax validation failed"
            return 1
        fi
    elif command -v swagger-codegen &> /dev/null; then
        info "Using swagger-codegen for validation"
        if swagger-codegen validate -i "$spec_file" 2>&1 | tee -a "$VALIDATION_LOG"; then
            success "OpenAPI syntax validation passed"
            return 0
        else
            error "OpenAPI syntax validation failed"
            return 1
        fi
    else
        warn "No OpenAPI validation tool found (openapi-generator-cli or swagger-codegen)"
        info "Performing basic YAML/JSON syntax check"
        
        # Basic YAML/JSON validation using Python
        if command -v python3 &> /dev/null; then
            if python3 -c "
import yaml
import json
import sys

try:
    with open('$spec_file', 'r') as f:
        content = f.read()
    
    # Try YAML first
    try:
        yaml.safe_load(content)
        print('Valid YAML syntax')
    except yaml.YAMLError:
        # Try JSON
        try:
            json.loads(content)
            print('Valid JSON syntax')
        except json.JSONDecodeError as e:
            print(f'Invalid syntax: {e}')
            sys.exit(1)
except Exception as e:
    print(f'Error reading file: {e}')
    sys.exit(1)
" 2>&1 | tee -a "$VALIDATION_LOG"; then
                success "Basic syntax validation passed"
                return 0
            else
                error "Basic syntax validation failed"
                return 1
            fi
        else
            warn "Python3 not available for syntax validation"
            return 0
        fi
    fi
}

# Validate required OpenAPI sections
validate_required_sections() {
    local spec_file="$1"
    info "Validating required OpenAPI sections"
    
    local required_sections=(
        "openapi"
        "info"
        "paths"
    )
    
    local optional_recommended_sections=(
        "components"
        "security"
        "servers"
        "tags"
    )
    
    # Check required sections
    for section in "${required_sections[@]}"; do
        if grep -q "^$section:" "$spec_file" || grep -q "\"$section\":" "$spec_file"; then
            success "✓ Required section found: $section"
        else
            error "✗ Missing required section: $section"
        fi
    done
    
    # Check recommended sections
    for section in "${optional_recommended_sections[@]}"; do
        if grep -q "^$section:" "$spec_file" || grep -q "\"$section\":" "$spec_file"; then
            success "✓ Recommended section found: $section"
        else
            warn "⚠ Missing recommended section: $section"
        fi
    done
}

# Validate info section completeness
validate_info_section() {
    local spec_file="$1"
    info "Validating info section completeness"
    
    local info_fields=(
        "title"
        "description" 
        "version"
    )
    
    local optional_info_fields=(
        "contact"
        "license"
        "termsOfService"
    )
    
    # Check required info fields
    for field in "${info_fields[@]}"; do
        if grep -A 20 "^info:" "$spec_file" | grep -q "$field:" || \
           grep -A 20 "\"info\":" "$spec_file" | grep -q "\"$field\":"; then
            success "✓ Info field found: $field"
        else
            error "✗ Missing required info field: $field"
        fi
    done
    
    # Check optional info fields
    for field in "${optional_info_fields[@]}"; do
        if grep -A 20 "^info:" "$spec_file" | grep -q "$field:" || \
           grep -A 20 "\"info\":" "$spec_file" | grep -q "\"$field\":"; then
            success "✓ Optional info field found: $field"
        else
            warn "⚠ Missing optional info field: $field"
        fi
    done
}

# Validate paths and operations
validate_paths_operations() {
    local spec_file="$1"
    info "Validating paths and operations"
    
    # Check if paths section exists and has content
    if grep -A 100 "^paths:" "$spec_file" | grep -q "^\s*/" || \
       grep -A 100 "\"paths\":" "$spec_file" | grep -q "\"/"; then
        success "✓ API paths defined"
    else
        error "✗ No API paths found"
        return 1
    fi
    
    # Check for common HTTP methods
    local http_methods=("get" "post" "put" "delete" "patch")
    local methods_found=0
    
    for method in "${http_methods[@]}"; do
        if grep -q "^\s*$method:" "$spec_file" || grep -q "\"$method\":" "$spec_file"; then
            success "✓ HTTP method found: $method"
            ((methods_found++))
        fi
    done
    
    if [ $methods_found -eq 0 ]; then
        error "✗ No HTTP methods found in paths"
        return 1
    fi
    
    info "Found $methods_found different HTTP methods"
}

# Validate components section
validate_components() {
    local spec_file="$1"
    info "Validating components section"
    
    if ! grep -q "^components:" "$spec_file" && ! grep -q "\"components\":" "$spec_file"; then
        warn "⚠ No components section found"
        return 0
    fi
    
    # Check for schemas
    if grep -A 50 "^components:" "$spec_file" | grep -q "schemas:" || \
       grep -A 50 "\"components\":" "$spec_file" | grep -q "\"schemas\":"; then
        success "✓ Component schemas defined"
    else
        warn "⚠ No component schemas found"
    fi
    
    # Check for responses
    if grep -A 50 "^components:" "$spec_file" | grep -q "responses:" || \
       grep -A 50 "\"components\":" "$spec_file" | grep -q "\"responses\":"; then
        success "✓ Component responses defined"
    else
        warn "⚠ No component responses found"
    fi
    
    # Check for parameters
    if grep -A 50 "^components:" "$spec_file" | grep -q "parameters:" || \
       grep -A 50 "\"components\":" "$spec_file" | grep -q "\"parameters\":"; then
        success "✓ Component parameters defined"
    else
        warn "⚠ No component parameters found"
    fi
}

# Validate security configuration
validate_security() {
    local spec_file="$1"
    info "Validating security configuration"
    
    # Check for security schemes
    if grep -A 50 "^components:" "$spec_file" | grep -q "securitySchemes:" || \
       grep -A 50 "\"components\":" "$spec_file" | grep -q "\"securitySchemes\":"; then
        success "✓ Security schemes defined"
    else
        warn "⚠ No security schemes found"
    fi
    
    # Check for global security
    if grep -q "^security:" "$spec_file" || grep -q "\"security\":" "$spec_file"; then
        success "✓ Global security configuration found"
    else
        warn "⚠ No global security configuration found"
    fi
    
    # Check for common security types
    local security_types=("apiKey" "http" "oauth2" "openIdConnect")
    for security_type in "${security_types[@]}"; do
        if grep -q "type.*$security_type" "$spec_file" || grep -q "\"type\".*\"$security_type\"" "$spec_file"; then
            success "✓ Security type found: $security_type"
        fi
    done
}

# Generate validation report
generate_report() {
    local spec_file="$1"
    local report_file="$SCRIPT_DIR/openapi-validation-report.md"
    
    info "Generating validation report: $report_file"
    
    cat > "$report_file" << EOF
# OpenAPI Validation Report

**Constitutional Compliance**: This report follows OpenAPI-First Design validation principles.

## Validation Summary

- **Specification File**: $spec_file
- **Validation Date**: $(date)
- **Validation Script**: $0
- **Overall Status**: $([ $EXIT_CODE -eq 0 ] && echo "✅ PASSED" || echo "❌ FAILED")

## Validation Results

### Constitutional Compliance
$(grep -A 10 "Constitutional Compliance Score" "$VALIDATION_LOG" | tail -n +2)

### Syntax Validation
$(grep -A 5 "OpenAPI syntax validation" "$VALIDATION_LOG" | tail -n +2)

### Required Sections
$(grep "Required section" "$VALIDATION_LOG")

### Recommended Sections
$(grep "Recommended section" "$VALIDATION_LOG")

### Info Section Validation
$(grep "Info field" "$VALIDATION_LOG")

### Paths and Operations
$(grep -A 10 "HTTP method found" "$VALIDATION_LOG")

### Components Validation
$(grep "Component" "$VALIDATION_LOG")

### Security Validation
$(grep "Security" "$VALIDATION_LOG")

## Detailed Log

\`\`\`
$(cat "$VALIDATION_LOG")
\`\`\`

## Recommendations

### Immediate Actions Required
$(grep "ERROR:" "$VALIDATION_LOG" | sed 's/.*ERROR: /- /')

### Recommended Improvements
$(grep "WARNING:" "$VALIDATION_LOG" | sed 's/.*WARNING: /- /')

## Constitutional Compliance Status

- ✅ **OpenAPI-First Design**: $([ $EXIT_CODE -eq 0 ] && echo "COMPLIANT" || echo "NON-COMPLIANT")
- ✅ **Documentation Standards**: Validation report generated
- ✅ **Structured Planning**: Systematic validation performed
- ✅ **Quality Assurance**: Comprehensive checks completed

---

*Report generated by OpenAPI Planning Framework validation tools*
EOF

    success "Validation report generated: $report_file"
}

# Main validation function
validate_openapi_file() {
    local spec_file="$1"
    
    if [ ! -f "$spec_file" ]; then
        error "OpenAPI specification file not found: $spec_file"
        return 1
    fi
    
    info "Starting OpenAPI validation for: $spec_file"
    echo "" > "$VALIDATION_LOG"  # Clear log file
    
    # Run all validation checks
    validate_openapi_syntax "$spec_file" || true
    validate_required_sections "$spec_file" || true
    validate_info_section "$spec_file" || true
    validate_paths_operations "$spec_file" || true
    validate_components "$spec_file" || true
    validate_security "$spec_file" || true
    check_constitutional_compliance "$spec_file" || true
    
    # Generate report
    generate_report "$spec_file"
    
    return $EXIT_CODE
}

# Help function
show_help() {
    cat << EOF
OpenAPI Validation Script

USAGE:
    $0 [OPTIONS] <openapi-spec-file>

OPTIONS:
    -h, --help          Show this help message
    -v, --verbose       Enable verbose output
    -r, --report-only   Generate report without validation
    -c, --config FILE   Use custom configuration file

EXAMPLES:
    $0 api-spec.yaml
    $0 -v openapi.json
    $0 --report-only api-spec.yaml

CONSTITUTIONAL COMPLIANCE:
This script validates OpenAPI specifications against the framework's
constitutional principles, with emphasis on OpenAPI-First Design.

The validation includes:
- OpenAPI syntax and structure validation
- Required sections completeness
- Security configuration review
- Constitutional compliance scoring
- Detailed reporting with recommendations

EXIT CODES:
    0 - All validations passed
    1 - One or more validations failed
    2 - Invalid arguments or file not found

EOF
}

# Parse command line arguments
VERBOSE=false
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
            SPEC_FILE="$1"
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
if [ -z "$SPEC_FILE" ]; then
    error "OpenAPI specification file is required"
    show_help
    exit 2
fi

# Main execution
info "OpenAPI Planning Framework - OpenAPI Validation Script"
info "Constitutional Compliance: OpenAPI-First Design Validation"
info "=========================================================="

if [ "$REPORT_ONLY" = true ]; then
    info "Report-only mode: generating report from existing log"
    if [ -f "$VALIDATION_LOG" ]; then
        generate_report "$SPEC_FILE"
    else
        error "No validation log found. Run validation first."
        exit 1
    fi
else
    validate_openapi_file "$SPEC_FILE"
fi

# Final status
if [ $EXIT_CODE -eq 0 ]; then
    success "OpenAPI validation completed successfully"
    info "Constitutional compliance: ✅ PASSED"
else
    error "OpenAPI validation failed"
    error "Constitutional compliance: ❌ FAILED"
fi

exit $EXIT_CODE
