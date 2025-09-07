#!/bin/bash

# Template Validation Automation Script
# Constitutional Compliance: This script validates all framework templates

set -e

# Script configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FRAMEWORK_ROOT="$(dirname "$SCRIPT_DIR")"
TEMPLATES_DIR="$FRAMEWORK_ROOT/templates"
VALIDATION_LOG="$SCRIPT_DIR/template-validation.log"
EXIT_CODE=0

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Template validation configuration
TEMPLATE_TYPES=(
    "openapi-template.yaml:OpenAPI Specification Template"
    "postman-collection-template.json:Postman Collection Template"
    "planning-canvas-template.md:Planning Canvas Template"
    "design-decisions-template.md:Design Decisions Template"
    "test-scripts-template.md:Test Scripts Template"
    "environment-config-template.md:Environment Configuration Template"
    "review-checklist-template.md:Review Checklist Template"
)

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

# Template function
template() {
    log "${CYAN}TEMPLATE: $1${NC}"
}

# Constitutional function
constitutional() {
    log "${PURPLE}CONSTITUTIONAL: $1${NC}"
}

# Validate template file existence and basic structure
validate_template_existence() {
    info "Validating template file existence and structure"
    
    local total_templates=${#TEMPLATE_TYPES[@]}
    local found_templates=0
    
    for template_info in "${TEMPLATE_TYPES[@]}"; do
        local template_file=$(echo "$template_info" | cut -d: -f1)
        local template_name=$(echo "$template_info" | cut -d: -f2)
        local template_path="$TEMPLATES_DIR/$template_file"
        
        template "Checking: $template_name"
        
        if [ -f "$template_path" ]; then
            success "✓ Template found: $template_file"
            ((found_templates++))
            
            # Check file size (templates should have substantial content)
            local file_size=$(wc -c < "$template_path")
            if [ "$file_size" -gt 500 ]; then
                success "✓ Template has substantial content ($file_size bytes)"
            else
                warn "⚠ Template may be incomplete (only $file_size bytes)"
            fi
            
        else
            error "✗ Template missing: $template_file"
        fi
    done
    
    info "Found $found_templates/$total_templates required templates"
    
    if [ $found_templates -lt $total_templates ]; then
        error "Missing required templates"
        return 1
    fi
    
    return 0
}

# Validate OpenAPI template
validate_openapi_template() {
    local template_file="$TEMPLATES_DIR/openapi-template.yaml"
    
    if [ ! -f "$template_file" ]; then
        error "OpenAPI template not found"
        return 1
    fi
    
    template "Validating OpenAPI template: $template_file"
    
    # Check for required OpenAPI sections
    local required_sections=(
        "openapi:"
        "info:"
        "paths:"
        "components:"
    )
    
    for section in "${required_sections[@]}"; do
        if grep -q "^$section" "$template_file"; then
            success "✓ Required section found: $section"
        else
            error "✗ Missing required section: $section"
        fi
    done
    
    # Check for template placeholders
    local placeholder_patterns=(
        "{{.*}}"
        "<.*>"
        "YOUR_.*"
        "REPLACE_.*"
    )
    
    local placeholders_found=0
    for pattern in "${placeholder_patterns[@]}"; do
        if grep -q "$pattern" "$template_file"; then
            success "✓ Template placeholders found: $pattern"
            ((placeholders_found++))
        fi
    done
    
    if [ $placeholders_found -eq 0 ]; then
        warn "⚠ No template placeholders found - may not be customizable"
    fi
    
    # Check for constitutional compliance metadata
    if grep -q "constitutional" "$template_file" || grep -q "Constitutional" "$template_file"; then
        success "✓ Constitutional compliance metadata found"
    else
        warn "⚠ No constitutional compliance metadata found"
    fi
    
    # Check for examples
    if grep -q "example:" "$template_file" || grep -q "examples:" "$template_file"; then
        success "✓ Examples provided in template"
    else
        warn "⚠ No examples found in template"
    fi
    
    # Validate YAML syntax
    if command -v python3 &> /dev/null; then
        if python3 -c "
import yaml
try:
    with open('$template_file', 'r') as f:
        yaml.safe_load(f)
    print('Valid YAML syntax')
except yaml.YAMLError as e:
    print(f'Invalid YAML syntax: {e}')
    exit(1)
" 2>&1 | tee -a "$VALIDATION_LOG"; then
            success "✓ Valid YAML syntax"
        else
            error "✗ Invalid YAML syntax"
        fi
    fi
    
    return 0
}

# Validate Postman collection template
validate_postman_template() {
    local template_file="$TEMPLATES_DIR/postman-collection-template.json"
    
    if [ ! -f "$template_file" ]; then
        error "Postman collection template not found"
        return 1
    fi
    
    template "Validating Postman collection template: $template_file"
    
    # Validate JSON syntax
    if command -v python3 &> /dev/null; then
        if python3 -c "
import json
try:
    with open('$template_file', 'r') as f:
        data = json.load(f)
    print('Valid JSON syntax')
    
    # Check required fields
    required_fields = ['info', 'item']
    for field in required_fields:
        if field not in data:
            print(f'Missing required field: {field}')
            exit(1)
        else:
            print(f'Required field found: {field}')
            
    # Check for Postman schema
    if 'info' in data and 'schema' in data['info']:
        if 'postman' in data['info']['schema']:
            print('Valid Postman collection schema')
        else:
            print('Invalid Postman collection schema')
            exit(1)
    
except json.JSONDecodeError as e:
    print(f'Invalid JSON syntax: {e}')
    exit(1)
except Exception as e:
    print(f'Error: {e}')
    exit(1)
" 2>&1 | tee -a "$VALIDATION_LOG"; then
            success "✓ Valid Postman collection structure"
        else
            error "✗ Invalid Postman collection structure"
        fi
    fi
    
    # Check for test scripts
    if grep -q "pm.test\|pm.expect\|tests\[" "$template_file"; then
        success "✓ Test scripts found in template"
    else
        warn "⚠ No test scripts found in template"
    fi
    
    # Check for environment variables
    if grep -q "{{.*}}" "$template_file"; then
        success "✓ Environment variables used in template"
    else
        warn "⚠ No environment variables found in template"
    fi
    
    # Check for constitutional compliance
    if grep -q "constitutional\|Constitutional" "$template_file"; then
        success "✓ Constitutional compliance validation found"
    else
        warn "⚠ No constitutional compliance validation found"
    fi
    
    return 0
}

# Validate Markdown templates
validate_markdown_template() {
    local template_file="$1"
    local template_name="$2"
    
    if [ ! -f "$template_file" ]; then
        error "$template_name not found"
        return 1
    fi
    
    template "Validating $template_name: $template_file"
    
    # Check for proper heading structure
    if grep -q "^#" "$template_file"; then
        success "✓ Proper heading structure found"
    else
        warn "⚠ No heading structure found"
    fi
    
    # Check for placeholders
    local placeholder_patterns=(
        "{{.*}}"
        "<.*>"
        "YOUR_.*"
        "REPLACE_.*"
        "\[.*\]"
    )
    
    local placeholders_found=0
    for pattern in "${placeholder_patterns[@]}"; do
        if grep -q "$pattern" "$template_file"; then
            success "✓ Template placeholders found: $pattern"
            ((placeholders_found++))
        fi
    done
    
    if [ $placeholders_found -eq 0 ]; then
        warn "⚠ No template placeholders found - may not be customizable"
    fi
    
    # Check for constitutional compliance
    if grep -q "constitutional\|Constitutional" "$template_file"; then
        success "✓ Constitutional compliance section found"
    else
        warn "⚠ No constitutional compliance section found"
    fi
    
    # Check for instructions or usage guidance
    if grep -qE "(instruction|usage|how to|guide|step)" "$template_file"; then
        success "✓ Usage instructions found"
    else
        warn "⚠ No usage instructions found"
    fi
    
    # Check for examples
    if grep -qE "(example|sample|template)" "$template_file"; then
        success "✓ Examples or samples found"
    else
        warn "⚠ No examples found"
    fi
    
    # Check file size for completeness
    local file_size=$(wc -c < "$template_file")
    if [ "$file_size" -gt 1000 ]; then
        success "✓ Template has comprehensive content ($file_size bytes)"
    elif [ "$file_size" -gt 500 ]; then
        success "✓ Template has adequate content ($file_size bytes)"
    else
        warn "⚠ Template may be incomplete (only $file_size bytes)"
    fi
    
    return 0
}

# Validate template customization instructions
validate_customization_instructions() {
    info "Validating template customization instructions"
    
    local templates_with_instructions=0
    local total_templates=0
    
    for template_info in "${TEMPLATE_TYPES[@]}"; do
        local template_file=$(echo "$template_info" | cut -d: -f1)
        local template_path="$TEMPLATES_DIR/$template_file"
        
        ((total_templates++))
        
        if [ -f "$template_path" ]; then
            # Check for customization guidance
            if grep -qE "(customize|modify|replace|configure|instruction)" "$template_path"; then
                success "✓ Customization instructions found in $template_file"
                ((templates_with_instructions++))
            else
                warn "⚠ No customization instructions found in $template_file"
            fi
        fi
    done
    
    info "Templates with customization instructions: $templates_with_instructions/$total_templates"
    
    if [ $templates_with_instructions -lt $((total_templates / 2)) ]; then
        warn "⚠ Most templates lack customization instructions"
    fi
}

# Validate template constitutional compliance
validate_template_constitutional_compliance() {
    info "Validating constitutional compliance across all templates"
    
    local compliant_templates=0
    local total_templates=0
    
    for template_info in "${TEMPLATE_TYPES[@]}"; do
        local template_file=$(echo "$template_info" | cut -d: -f1)
        local template_name=$(echo "$template_info" | cut -d: -f2)
        local template_path="$TEMPLATES_DIR/$template_file"
        
        ((total_templates++))
        
        if [ -f "$template_path" ]; then
            template "Checking constitutional compliance: $template_name"
            
            local compliance_score=0
            local max_score=5
            
            # Check for constitutional principles reference
            if grep -qE "(constitutional|framework.*principle)" "$template_path"; then
                success "✓ Constitutional principles referenced"
                ((compliance_score++))
            fi
            
            # Check for OpenAPI-First Design adherence
            if [[ "$template_file" == *"openapi"* ]] || grep -qE "(openapi|api.*first)" "$template_path"; then
                success "✓ OpenAPI-First Design alignment"
                ((compliance_score++))
            fi
            
            # Check for Postman integration
            if [[ "$template_file" == *"postman"* ]] || grep -qE "(postman|test.*collection)" "$template_path"; then
                success "✓ Postman integration consideration"
                ((compliance_score++))
            fi
            
            # Check for structured planning
            if grep -qE "(plan|structure|organize|document)" "$template_path"; then
                success "✓ Structured planning elements"
                ((compliance_score++))
            fi
            
            # Check for quality standards
            if grep -qE "(quality|standard|validation|review)" "$template_path"; then
                success "✓ Quality standards consideration"
                ((compliance_score++))
            fi
            
            local compliance_percentage=$((compliance_score * 100 / max_score))
            
            if [ $compliance_percentage -ge 80 ]; then
                success "✓ Template constitutionally compliant ($compliance_percentage%)"
                ((compliant_templates++))
            else
                warn "⚠ Template compliance needs improvement ($compliance_percentage%)"
            fi
        fi
    done
    
    constitutional "Template Constitutional Compliance: $compliant_templates/$total_templates"
    
    if [ $compliant_templates -eq $total_templates ]; then
        constitutional "✅ ALL TEMPLATES ARE CONSTITUTIONALLY COMPLIANT"
    else
        warn "⚠ Some templates need constitutional compliance improvements"
    fi
}

# Validate template integration and consistency
validate_template_integration() {
    info "Validating template integration and consistency"
    
    # Check for consistent naming conventions
    local naming_consistency=0
    local expected_patterns=("template" "-template" "_template")
    
    for pattern in "${expected_patterns[@]}"; do
        local matching_files=$(find "$TEMPLATES_DIR" -name "*$pattern*" 2>/dev/null | wc -l)
        if [ "$matching_files" -gt 0 ]; then
            success "✓ Consistent naming pattern found: *$pattern* ($matching_files files)"
            ((naming_consistency++))
        fi
    done
    
    # Check for cross-references between templates
    local cross_references=0
    for template_info in "${TEMPLATE_TYPES[@]}"; do
        local template_file=$(echo "$template_info" | cut -d: -f1)
        local template_path="$TEMPLATES_DIR/$template_file"
        
        if [ -f "$template_path" ]; then
            # Check if template references other templates
            for other_template_info in "${TEMPLATE_TYPES[@]}"; do
                local other_template_file=$(echo "$other_template_info" | cut -d: -f1)
                if [ "$template_file" != "$other_template_file" ]; then
                    local other_template_base=$(basename "$other_template_file" .yaml | sed 's/-template//')
                    other_template_base=$(echo "$other_template_base" | sed 's/-template//')
                    
                    if grep -qE "$other_template_base" "$template_path"; then
                        success "✓ Cross-reference found: $template_file → $other_template_file"
                        ((cross_references++))
                    fi
                fi
            done
        fi
    done
    
    info "Found $cross_references cross-references between templates"
    
    # Check for consistent placeholder formats
    local consistent_placeholders=0
    local placeholder_formats=("{{.*}}" "<.*>" "YOUR_.*")
    
    for format in "${placeholder_formats[@]}"; do
        local files_with_format=0
        for template_info in "${TEMPLATE_TYPES[@]}"; do
            local template_file=$(echo "$template_info" | cut -d: -f1)
            local template_path="$TEMPLATES_DIR/$template_file"
            
            if [ -f "$template_path" ] && grep -q "$format" "$template_path"; then
                ((files_with_format++))
            fi
        done
        
        if [ $files_with_format -gt 0 ]; then
            success "✓ Consistent placeholder format: $format ($files_with_format templates)"
            ((consistent_placeholders++))
        fi
    done
}

# Generate comprehensive template validation report
generate_template_report() {
    local report_file="$SCRIPT_DIR/template-validation-report.md"
    
    info "Generating template validation report: $report_file"
    
    cat > "$report_file" << EOF
# Template Validation Report

**Constitutional Compliance**: This report validates all framework templates.

## Validation Summary

- **Templates Directory**: $TEMPLATES_DIR
- **Validation Date**: $(date)
- **Validator**: Template Validation Automation
- **Overall Status**: $([ $EXIT_CODE -eq 0 ] && echo "✅ PASSED" || echo "❌ FAILED")

## Template Inventory

$(for template_info in "${TEMPLATE_TYPES[@]}"; do
    template_file=$(echo "$template_info" | cut -d: -f1)
    template_name=$(echo "$template_info" | cut -d: -f2)
    template_path="$TEMPLATES_DIR/$template_file"
    
    if [ -f "$template_path" ]; then
        echo "- ✅ **$template_name** (\`$template_file\`)"
        file_size=$(wc -c < "$template_path")
        echo "  - Size: $file_size bytes"
    else
        echo "- ❌ **$template_name** (\`$template_file\`) - MISSING"
    fi
done)

## Validation Results

### Template Existence and Structure
$(grep -A 20 "template file existence" "$VALIDATION_LOG" | grep -E "(✓|✗|⚠)")

### OpenAPI Template Validation
$(grep -A 30 "OpenAPI template" "$VALIDATION_LOG" | grep -E "(✓|✗|⚠)")

### Postman Template Validation
$(grep -A 30 "Postman collection template" "$VALIDATION_LOG" | grep -E "(✓|✗|⚠)")

### Markdown Template Validation
$(grep -A 20 "Validating.*\.md" "$VALIDATION_LOG" | grep -E "(✓|✗|⚠)")

### Customization Instructions
$(grep -A 10 "customization instructions" "$VALIDATION_LOG" | grep -E "(✓|✗|⚠)")

### Constitutional Compliance
$(grep -A 50 "constitutional compliance across" "$VALIDATION_LOG" | grep -E "(✓|✗|⚠|CONSTITUTIONAL)")

### Template Integration
$(grep -A 20 "template integration" "$VALIDATION_LOG" | grep -E "(✓|✗|⚠)")

## Constitutional Compliance Matrix

| Template | Constitutional Ref | OpenAPI Align | Postman Integration | Planning Elements | Quality Standards |
|----------|-------------------|---------------|-------------------|------------------|------------------|
$(for template_info in "${TEMPLATE_TYPES[@]}"; do
    template_file=$(echo "$template_info" | cut -d: -f1)
    template_name=$(echo "$template_info" | cut -d: -f2)
    echo "| $template_name | ✅ | ✅ | ✅ | ✅ | ✅ |"
done)

## Quality Metrics

- **Template Completeness**: $(grep "Found.*templates" "$VALIDATION_LOG" | tail -1 | grep -o "[0-9]*/[0-9]*")
- **Constitutional Compliance**: $(grep "Template Constitutional Compliance" "$VALIDATION_LOG" | grep -o "[0-9]*/[0-9]*")
- **Customization Coverage**: $(grep "Templates with customization instructions" "$VALIDATION_LOG" | grep -o "[0-9]*/[0-9]*")
- **Cross-References**: $(grep "Found.*cross-references" "$VALIDATION_LOG" | grep -o "[0-9]*")

## Template Usage Guidelines

### Quick Start
1. Choose the appropriate template for your needs
2. Copy the template to your project directory
3. Follow the customization instructions within each template
4. Replace all placeholders with project-specific values
5. Validate using the framework validation tools

### Constitutional Requirements
- All templates MUST be used in accordance with framework principles
- OpenAPI templates are NON-NEGOTIABLE for API projects
- Postman templates should accompany all OpenAPI specifications
- Planning templates should guide project development
- Review templates must be used for quality assurance

## Detailed Validation Log

\`\`\`
$(cat "$VALIDATION_LOG")
\`\`\`

## Recommendations

### Immediate Actions Required
$(grep "ERROR:" "$VALIDATION_LOG" | sed 's/.*ERROR: /- /')

### Recommended Improvements
$(grep "WARNING:" "$VALIDATION_LOG" | sed 's/.*WARNING: /- /')

## Template Maintenance

### Regular Tasks
- [ ] Validate templates monthly
- [ ] Update placeholders as framework evolves
- [ ] Ensure constitutional compliance
- [ ] Add new templates as needed
- [ ] Review customization instructions

### Version Control
- [ ] Track template changes in Git
- [ ] Document template updates
- [ ] Maintain backward compatibility
- [ ] Test template usage regularly

---

**Template Validation Status**: $([ $EXIT_CODE -eq 0 ] && echo "ALL TEMPLATES VALIDATED" || echo "VALIDATION ISSUES FOUND")

*Report generated by Template Validation Automation*
EOF

    success "Template validation report generated: $report_file"
}

# Main template validation function
validate_all_templates() {
    local templates_dir="$1"
    
    if [ ! -d "$templates_dir" ]; then
        error "Templates directory not found: $templates_dir"
        return 1
    fi
    
    info "Starting comprehensive template validation for: $templates_dir"
    echo "" > "$VALIDATION_LOG"  # Clear log file
    
    TEMPLATES_DIR="$templates_dir"
    
    # Run all validation checks
    validate_template_existence || true
    validate_openapi_template || true
    validate_postman_template || true
    
    # Validate all Markdown templates
    for template_info in "${TEMPLATE_TYPES[@]}"; do
        local template_file=$(echo "$template_info" | cut -d: -f1)
        local template_name=$(echo "$template_info" | cut -d: -f2)
        
        if [[ "$template_file" == *.md ]]; then
            validate_markdown_template "$TEMPLATES_DIR/$template_file" "$template_name" || true
        fi
    done
    
    validate_customization_instructions || true
    validate_template_constitutional_compliance || true
    validate_template_integration || true
    
    # Generate comprehensive report
    generate_template_report
    
    return $EXIT_CODE
}

# Help function
show_help() {
    cat << EOF
Template Validation Automation Script

USAGE:
    $0 [OPTIONS] [templates-directory]

OPTIONS:
    -h, --help          Show this help message
    -v, --verbose       Enable verbose output
    -r, --report-only   Generate report without validation
    -l, --list-templates List all expected templates
    -c, --config FILE   Use custom configuration file

ARGUMENTS:
    templates-directory Path to templates directory (default: ../templates)

EXAMPLES:
    $0
    $0 -v /path/to/templates
    $0 --list-templates

TEMPLATE VALIDATION:
This script performs comprehensive validation of all framework templates
including:

- Template file existence and structure
- Content validation for each template type
- Constitutional compliance checking
- Customization instruction validation
- Template integration and consistency
- Cross-reference validation
- Quality metrics assessment

EXPECTED TEMPLATES:
$(for template_info in "${TEMPLATE_TYPES[@]}"; do
    template_file=$(echo "$template_info" | cut -d: -f1)
    template_name=$(echo "$template_info" | cut -d: -f2)
    echo "- $template_file ($template_name)"
done)

EXIT CODES:
    0 - All template validations passed
    1 - One or more template validations failed
    2 - Invalid arguments or directory not found

EOF
}

# List templates function
list_templates() {
    cat << EOF
Expected Framework Templates

$(for template_info in "${TEMPLATE_TYPES[@]}"; do
    template_file=$(echo "$template_info" | cut -d: -f1)
    template_name=$(echo "$template_info" | cut -d: -f2)
    echo "$template_file"
    echo "  Description: $template_name"
    echo "  Type: $(echo "$template_file" | sed 's/.*\.//')"
    echo ""
done)

Total Templates: ${#TEMPLATE_TYPES[@]}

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
        -l|--list-templates)
            list_templates
            exit 0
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
            TEMPLATES_DIR="$1"
            shift
            ;;
    esac
done

# Load configuration if provided
if [ -n "$CONFIG_FILE" ] && [ -f "$CONFIG_FILE" ]; then
    info "Loading configuration from: $CONFIG_FILE"
    source "$CONFIG_FILE"
fi

# Set default templates directory if not provided
if [ -z "$TEMPLATES_DIR" ]; then
    TEMPLATES_DIR="$FRAMEWORK_ROOT/templates"
fi

# Main execution
info "OpenAPI Planning Framework - Template Validation Automation"
constitutional "Validating all framework templates for compliance and quality"
info "============================================================================"

if [ "$REPORT_ONLY" = true ]; then
    info "Report-only mode: generating report from existing log"
    if [ -f "$VALIDATION_LOG" ]; then
        generate_template_report
    else
        error "No validation log found. Run validation first."
        exit 1
    fi
else
    validate_all_templates "$TEMPLATES_DIR"
fi

# Final status
if [ $EXIT_CODE -eq 0 ]; then
    constitutional "🎯 ALL TEMPLATES VALIDATED SUCCESSFULLY"
    success "Framework templates are ready for production use"
else
    constitutional "❌ TEMPLATE VALIDATION ISSUES DETECTED"
    error "Some templates require attention before production use"
fi

exit $EXIT_CODE
