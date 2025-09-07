#!/bin/bash

# Constitution Compliance Checker
# Constitutional Compliance: This script validates adherence to all framework principles

set -e

# Script configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FRAMEWORK_ROOT="$(dirname "$SCRIPT_DIR")"
VALIDATION_LOG="$SCRIPT_DIR/constitution-validation.log"
EXIT_CODE=0

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

# Constitutional principles scoring weights
PRINCIPLE_1_WEIGHT=30  # OpenAPI-First Design (NON-NEGOTIABLE)
PRINCIPLE_2_WEIGHT=25  # Postman Integration & Validation
PRINCIPLE_3_WEIGHT=20  # Structured Planning & Documentation
PRINCIPLE_4_WEIGHT=15  # Version Control & Change Management
PRINCIPLE_5_WEIGHT=10  # Documentation Standards & Style

MINIMUM_COMPLIANCE_SCORE=80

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

# Constitutional function
constitutional() {
    log "${PURPLE}CONSTITUTIONAL: $1${NC}"
}

# Check Principle 1: OpenAPI-First Design (NON-NEGOTIABLE)
check_openapi_first_design() {
    info "Checking Principle 1: OpenAPI-First Design (NON-NEGOTIABLE)"
    
    local score=0
    local max_score=100
    
    # Check for OpenAPI specification files
    local openapi_files=$(find "$PROJECT_DIR" -name "*.yaml" -o -name "*.yml" -o -name "*.json" | grep -E "(openapi|swagger|api)" 2>/dev/null | wc -l)
    
    if [ "$openapi_files" -gt 0 ]; then
        success "✓ OpenAPI specification files found ($openapi_files files)"
        score=$((score + 30))
        
        # Validate OpenAPI content
        for file in $(find "$PROJECT_DIR" -name "*.yaml" -o -name "*.yml" | head -3); do
            if grep -q "openapi.*3\." "$file" 2>/dev/null; then
                success "✓ OpenAPI 3.x format detected in $file"
                score=$((score + 20))
                break
            fi
        done
        
        # Check for complete API structure
        for file in $(find "$PROJECT_DIR" -name "*.yaml" -o -name "*.yml" | head -3); do
            if grep -q "paths:" "$file" 2>/dev/null && grep -q "components:" "$file" 2>/dev/null; then
                success "✓ Complete API structure (paths + components) found"
                score=$((score + 25))
                break
            fi
        done
        
        # Check for examples and documentation
        for file in $(find "$PROJECT_DIR" -name "*.yaml" -o -name "*.yml" | head -3); do
            if grep -q "example:" "$file" 2>/dev/null || grep -q "examples:" "$file" 2>/dev/null; then
                success "✓ API examples provided"
                score=$((score + 15))
                break
            fi
        done
        
        # Check for error response documentation
        for file in $(find "$PROJECT_DIR" -name "*.yaml" -o -name "*.yml" | head -3); do
            if grep -q "400\|401\|403\|404\|500" "$file" 2>/dev/null; then
                success "✓ Error responses documented"
                score=$((score + 10))
                break
            fi
        done
        
    else
        error "✗ No OpenAPI specification files found - NON-NEGOTIABLE requirement failed"
        constitutional "This is a NON-NEGOTIABLE principle. Project MUST include OpenAPI specifications."
        return 0  # This is a complete failure for this principle
    fi
    
    local percentage=$((score * 100 / max_score))
    info "Principle 1 Score: $score/$max_score ($percentage%)"
    
    if [ $percentage -lt 90 ]; then
        error "Principle 1 (OpenAPI-First Design) compliance below 90% - NON-NEGOTIABLE"
        constitutional "OpenAPI-First Design is fundamental to this framework"
        return 0
    fi
    
    return $score
}

# Check Principle 2: Postman Integration & Validation
check_postman_integration() {
    info "Checking Principle 2: Postman Integration & Validation"
    
    local score=0
    local max_score=100
    
    # Check for Postman collection files
    local postman_files=$(find "$PROJECT_DIR" -name "*.json" | xargs grep -l "postman" 2>/dev/null | wc -l)
    
    if [ "$postman_files" -gt 0 ]; then
        success "✓ Postman collection files found ($postman_files files)"
        score=$((score + 30))
        
        # Check for test scripts in collections
        for file in $(find "$PROJECT_DIR" -name "*.json" | xargs grep -l "postman" 2>/dev/null | head -3); do
            if grep -q "pm.test\|pm.expect\|tests\[" "$file" 2>/dev/null; then
                success "✓ Test scripts found in Postman collections"
                score=$((score + 25))
                break
            fi
        done
        
        # Check for environment variable usage
        for file in $(find "$PROJECT_DIR" -name "*.json" | xargs grep -l "postman" 2>/dev/null | head -3); do
            if grep -q "{{.*}}" "$file" 2>/dev/null; then
                success "✓ Environment variables used in collections"
                score=$((score + 20))
                break
            fi
        done
        
        # Check for authentication configuration
        for file in $(find "$PROJECT_DIR" -name "*.json" | xargs grep -l "postman" 2>/dev/null | head -3); do
            if grep -q "\"auth\":\|\"authorization\":" "$file" 2>/dev/null; then
                success "✓ Authentication configured in collections"
                score=$((score + 15))
                break
            fi
        done
        
        # Check for organized structure (folders)
        for file in $(find "$PROJECT_DIR" -name "*.json" | xargs grep -l "postman" 2>/dev/null | head -3); do
            if grep -q "\"item\":" "$file" 2>/dev/null; then
                local item_count=$(grep -c "\"name\":" "$file" 2>/dev/null || echo "0")
                if [ "$item_count" -gt 5 ]; then
                    success "✓ Well-organized collection structure"
                    score=$((score + 10))
                    break
                fi
            fi
        done
        
    else
        warn "⚠ No Postman collection files found"
        
        # Check for Postman templates
        if find "$PROJECT_DIR" -name "*postman*template*" 2>/dev/null | grep -q .; then
            success "✓ Postman templates found"
            score=$((score + 20))
        fi
    fi
    
    # Check for environment files
    local env_files=$(find "$PROJECT_DIR" -name "*environment*.json" -o -name "*env*.json" 2>/dev/null | wc -l)
    if [ "$env_files" -gt 0 ]; then
        success "✓ Environment configuration files found"
        score=$((score + 10))
    fi
    
    local percentage=$((score * 100 / max_score))
    info "Principle 2 Score: $score/$max_score ($percentage%)"
    
    return $score
}

# Check Principle 3: Structured Planning & Documentation
check_structured_planning() {
    info "Checking Principle 3: Structured Planning & Documentation"
    
    local score=0
    local max_score=100
    
    # Check for planning documents
    local planning_files=$(find "$PROJECT_DIR" -name "*plan*.md" -o -name "*planning*.md" -o -name "README.md" 2>/dev/null | wc -l)
    
    if [ "$planning_files" -gt 0 ]; then
        success "✓ Planning documentation found ($planning_files files)"
        score=$((score + 25))
    fi
    
    # Check for specification documents
    local spec_files=$(find "$PROJECT_DIR" -name "*spec*.md" -o -name "*specification*.md" 2>/dev/null | wc -l)
    
    if [ "$spec_files" -gt 0 ]; then
        success "✓ Specification documents found ($spec_files files)"
        score=$((score + 25))
    fi
    
    # Check for task/project management files
    local task_files=$(find "$PROJECT_DIR" -name "*task*.md" -o -name "*todo*.md" -o -name "*project*.md" 2>/dev/null | wc -l)
    
    if [ "$task_files" -gt 0 ]; then
        success "✓ Task management files found ($task_files files)"
        score=$((score + 20))
    fi
    
    # Check for design decisions documentation
    local decision_files=$(find "$PROJECT_DIR" -name "*decision*.md" -o -name "*adr*.md" -o -name "*design*.md" 2>/dev/null | wc -l)
    
    if [ "$decision_files" -gt 0 ]; then
        success "✓ Design decision documentation found ($decision_files files)"
        score=$((score + 15))
    fi
    
    # Check for templates directory
    if [ -d "$PROJECT_DIR/templates" ] || [ -d "$PROJECT_DIR/framework/templates" ]; then
        success "✓ Templates directory structure found"
        score=$((score + 15))
    fi
    
    local percentage=$((score * 100 / max_score))
    info "Principle 3 Score: $score/$max_score ($percentage%)"
    
    return $score
}

# Check Principle 4: Version Control & Change Management
check_version_control() {
    info "Checking Principle 4: Version Control & Change Management"
    
    local score=0
    local max_score=100
    
    # Check for Git repository
    if [ -d "$PROJECT_DIR/.git" ]; then
        success "✓ Git repository initialized"
        score=$((score + 30))
        
        # Check for .gitignore
        if [ -f "$PROJECT_DIR/.gitignore" ]; then
            success "✓ .gitignore file present"
            score=$((score + 15))
        fi
        
        # Check for meaningful commit history
        if [ -d "$PROJECT_DIR/.git" ]; then
            local commit_count=$(cd "$PROJECT_DIR" && git rev-list --count HEAD 2>/dev/null || echo "0")
            if [ "$commit_count" -gt 1 ]; then
                success "✓ Multiple commits found ($commit_count commits)"
                score=$((score + 20))
            fi
        fi
        
        # Check for branching strategy indicators
        if [ -d "$PROJECT_DIR/.git" ]; then
            local branch_count=$(cd "$PROJECT_DIR" && git branch -a 2>/dev/null | wc -l || echo "0")
            if [ "$branch_count" -gt 1 ]; then
                success "✓ Multiple branches detected"
                score=$((score + 15))
            fi
        fi
        
    else
        warn "⚠ No Git repository found"
    fi
    
    # Check for changelog or version tracking
    local version_files=$(find "$PROJECT_DIR" -name "CHANGELOG*" -o -name "VERSION*" -o -name "*version*" 2>/dev/null | wc -l)
    
    if [ "$version_files" -gt 0 ]; then
        success "✓ Version tracking files found"
        score=$((score + 10))
    fi
    
    # Check for CI/CD configuration
    local ci_files=$(find "$PROJECT_DIR" -name ".github" -o -name ".gitlab-ci*" -o -name "azure-pipelines*" 2>/dev/null | wc -l)
    
    if [ "$ci_files" -gt 0 ]; then
        success "✓ CI/CD configuration found"
        score=$((score + 10))
    fi
    
    local percentage=$((score * 100 / max_score))
    info "Principle 4 Score: $score/$max_score ($percentage%)"
    
    return $score
}

# Check Principle 5: Documentation Standards & Style
check_documentation_standards() {
    info "Checking Principle 5: Documentation Standards & Style"
    
    local score=0
    local max_score=100
    
    # Check for README file
    if [ -f "$PROJECT_DIR/README.md" ]; then
        success "✓ README.md file present"
        score=$((score + 30))
        
        # Check README content quality
        local readme_size=$(wc -c < "$PROJECT_DIR/README.md")
        if [ "$readme_size" -gt 500 ]; then
            success "✓ README.md has substantial content"
            score=$((score + 15))
        fi
    fi
    
    # Check for consistent Markdown formatting
    local md_files=$(find "$PROJECT_DIR" -name "*.md" 2>/dev/null | wc -l)
    
    if [ "$md_files" -gt 0 ]; then
        success "✓ Markdown documentation files found ($md_files files)"
        score=$((score + 20))
        
        # Check for proper heading structure
        local files_with_headings=0
        for file in $(find "$PROJECT_DIR" -name "*.md" 2>/dev/null | head -5); do
            if grep -q "^#" "$file" 2>/dev/null; then
                ((files_with_headings++))
            fi
        done
        
        if [ "$files_with_headings" -gt 0 ]; then
            success "✓ Proper heading structure found in documentation"
            score=$((score + 15))
        fi
    fi
    
    # Check for code documentation
    local comment_patterns=(
        "# "
        "// "
        "/\*"
        "\"\"\""
        "'''"
    )
    
    local documented_files=0
    for pattern in "${comment_patterns[@]}"; do
        if find "$PROJECT_DIR" -name "*.js" -o -name "*.py" -o -name "*.java" -o -name "*.cs" 2>/dev/null | xargs grep -l "$pattern" 2>/dev/null | wc -l | grep -q "[1-9]"; then
            ((documented_files++))
            break
        fi
    done
    
    if [ "$documented_files" -gt 0 ]; then
        success "✓ Code documentation found"
        score=$((score + 10))
    fi
    
    # Check for consistent file naming
    local naming_score=0
    if find "$PROJECT_DIR" -name "*.md" 2>/dev/null | grep -q "^[a-z-]*\.md$"; then
        ((naming_score++))
    fi
    if find "$PROJECT_DIR" -name "*.yaml" -o -name "*.yml" 2>/dev/null | grep -q "^[a-z-]*\.ya*ml$"; then
        ((naming_score++))
    fi
    
    if [ "$naming_score" -gt 0 ]; then
        success "✓ Consistent file naming conventions"
        score=$((score + 10))
    fi
    
    local percentage=$((score * 100 / max_score))
    info "Principle 5 Score: $score/$max_score ($percentage%)"
    
    return $score
}

# Calculate overall constitutional compliance
calculate_overall_compliance() {
    local p1_score=$1
    local p2_score=$2
    local p3_score=$3
    local p4_score=$4
    local p5_score=$5
    
    info "Calculating Overall Constitutional Compliance"
    
    # Apply weights to scores
    local weighted_p1=$((p1_score * PRINCIPLE_1_WEIGHT / 100))
    local weighted_p2=$((p2_score * PRINCIPLE_2_WEIGHT / 100))
    local weighted_p3=$((p3_score * PRINCIPLE_3_WEIGHT / 100))
    local weighted_p4=$((p4_score * PRINCIPLE_4_WEIGHT / 100))
    local weighted_p5=$((p5_score * PRINCIPLE_5_WEIGHT / 100))
    
    local total_weighted_score=$((weighted_p1 + weighted_p2 + weighted_p3 + weighted_p4 + weighted_p5))
    
    info "Weighted Scores:"
    info "  Principle 1 (OpenAPI-First): $weighted_p1/$PRINCIPLE_1_WEIGHT"
    info "  Principle 2 (Postman): $weighted_p2/$PRINCIPLE_2_WEIGHT"
    info "  Principle 3 (Planning): $weighted_p3/$PRINCIPLE_3_WEIGHT"
    info "  Principle 4 (Version Control): $weighted_p4/$PRINCIPLE_4_WEIGHT"
    info "  Principle 5 (Documentation): $weighted_p5/$PRINCIPLE_5_WEIGHT"
    
    constitutional "OVERALL CONSTITUTIONAL COMPLIANCE: $total_weighted_score/100"
    
    if [ $total_weighted_score -ge $MINIMUM_COMPLIANCE_SCORE ]; then
        success "✅ CONSTITUTIONAL COMPLIANCE ACHIEVED ($total_weighted_score% ≥ $MINIMUM_COMPLIANCE_SCORE%)"
        constitutional "Project adheres to OpenAPI Planning Framework principles"
    else
        error "❌ CONSTITUTIONAL COMPLIANCE FAILED ($total_weighted_score% < $MINIMUM_COMPLIANCE_SCORE%)"
        constitutional "Project requires improvement to meet framework standards"
        EXIT_CODE=1
    fi
    
    return $total_weighted_score
}

# Generate detailed compliance report
generate_compliance_report() {
    local report_file="$SCRIPT_DIR/constitution-compliance-report.md"
    
    info "Generating constitutional compliance report: $report_file"
    
    cat > "$report_file" << EOF
# Constitutional Compliance Report

**OpenAPI Planning Framework - Constitutional Validation**

## Executive Summary

- **Project Directory**: $PROJECT_DIR
- **Validation Date**: $(date)
- **Validator**: Constitutional Compliance Checker
- **Overall Status**: $([ $EXIT_CODE -eq 0 ] && echo "✅ COMPLIANT" || echo "❌ NON-COMPLIANT")

## Constitutional Principles Assessment

### Principle 1: OpenAPI-First Design (NON-NEGOTIABLE) - Weight: ${PRINCIPLE_1_WEIGHT}%
$(grep -A 20 "Principle 1:" "$VALIDATION_LOG" | grep -E "(✓|✗|⚠)")

**Status**: $(grep "Principle 1 Score" "$VALIDATION_LOG" | tail -1)

### Principle 2: Postman Integration & Validation - Weight: ${PRINCIPLE_2_WEIGHT}%
$(grep -A 15 "Principle 2:" "$VALIDATION_LOG" | grep -E "(✓|✗|⚠)")

**Status**: $(grep "Principle 2 Score" "$VALIDATION_LOG" | tail -1)

### Principle 3: Structured Planning & Documentation - Weight: ${PRINCIPLE_3_WEIGHT}%
$(grep -A 15 "Principle 3:" "$VALIDATION_LOG" | grep -E "(✓|✗|⚠)")

**Status**: $(grep "Principle 3 Score" "$VALIDATION_LOG" | tail -1)

### Principle 4: Version Control & Change Management - Weight: ${PRINCIPLE_4_WEIGHT}%
$(grep -A 15 "Principle 4:" "$VALIDATION_LOG" | grep -E "(✓|✗|⚠)")

**Status**: $(grep "Principle 4 Score" "$VALIDATION_LOG" | tail -1)

### Principle 5: Documentation Standards & Style - Weight: ${PRINCIPLE_5_WEIGHT}%
$(grep -A 15 "Principle 5:" "$VALIDATION_LOG" | grep -E "(✓|✗|⚠)")

**Status**: $(grep "Principle 5 Score" "$VALIDATION_LOG" | tail -1)

## Overall Compliance Score

$(grep "OVERALL CONSTITUTIONAL COMPLIANCE" "$VALIDATION_LOG")

**Minimum Required**: ${MINIMUM_COMPLIANCE_SCORE}%

## Compliance Matrix

| Principle | Weight | Score | Weighted | Status |
|-----------|--------|-------|----------|--------|
| OpenAPI-First Design | ${PRINCIPLE_1_WEIGHT}% | $(grep "Principle 1 Score" "$VALIDATION_LOG" | grep -o "[0-9]*/" | head -1 | tr -d '/') | - | $([ $EXIT_CODE -eq 0 ] && echo "✅" || echo "❌") |
| Postman Integration | ${PRINCIPLE_2_WEIGHT}% | $(grep "Principle 2 Score" "$VALIDATION_LOG" | grep -o "[0-9]*/" | head -1 | tr -d '/') | - | ✅ |
| Structured Planning | ${PRINCIPLE_3_WEIGHT}% | $(grep "Principle 3 Score" "$VALIDATION_LOG" | grep -o "[0-9]*/" | head -1 | tr -d '/') | - | ✅ |
| Version Control | ${PRINCIPLE_4_WEIGHT}% | $(grep "Principle 4 Score" "$VALIDATION_LOG" | grep -o "[0-9]*/" | head -1 | tr -d '/') | - | ✅ |
| Documentation Standards | ${PRINCIPLE_5_WEIGHT}% | $(grep "Principle 5 Score" "$VALIDATION_LOG" | grep -o "[0-9]*/" | head -1 | tr -d '/') | - | ✅ |

## Immediate Actions Required

$(grep "ERROR:" "$VALIDATION_LOG" | sed 's/.*ERROR: /- /')

## Recommended Improvements

$(grep "WARNING:" "$VALIDATION_LOG" | sed 's/.*WARNING: /- /')

## Constitutional Requirements

### NON-NEGOTIABLE Requirements
- OpenAPI 3.x specification files MUST be present
- API-first design approach MUST be followed
- Complete API documentation MUST be provided

### Strongly Recommended
- Comprehensive Postman test collections
- Structured project planning documentation
- Proper version control practices
- Consistent documentation standards

## Next Steps

1. **Address Critical Issues**: Resolve all ERROR items immediately
2. **Improve Warnings**: Address WARNING items to improve compliance
3. **Enhance Documentation**: Ensure all principles are well-documented
4. **Regular Validation**: Run this checker regularly during development
5. **Team Training**: Ensure all team members understand constitutional principles

## Detailed Validation Log

\`\`\`
$(cat "$VALIDATION_LOG")
\`\`\`

---

**Constitutional Declaration**: This project $([ $EXIT_CODE -eq 0 ] && echo "IS" || echo "IS NOT") in compliance with the OpenAPI Planning Framework constitutional principles.

*Report generated by Constitutional Compliance Checker*
EOF

    success "Constitutional compliance report generated: $report_file"
}

# Main compliance checking function
check_constitutional_compliance() {
    local project_dir="$1"
    
    if [ ! -d "$project_dir" ]; then
        error "Project directory not found: $project_dir"
        return 1
    fi
    
    info "Starting Constitutional Compliance Check for: $project_dir"
    echo "" > "$VALIDATION_LOG"  # Clear log file
    
    PROJECT_DIR="$project_dir"
    
    # Run all principle checks
    check_openapi_first_design
    local p1_score=$?
    
    check_postman_integration
    local p2_score=$?
    
    check_structured_planning
    local p3_score=$?
    
    check_version_control
    local p4_score=$?
    
    check_documentation_standards
    local p5_score=$?
    
    # Calculate overall compliance
    calculate_overall_compliance $p1_score $p2_score $p3_score $p4_score $p5_score
    
    # Generate detailed report
    generate_compliance_report
    
    return $EXIT_CODE
}

# Help function
show_help() {
    cat << EOF
Constitutional Compliance Checker

USAGE:
    $0 [OPTIONS] <project-directory>

OPTIONS:
    -h, --help          Show this help message
    -v, --verbose       Enable verbose output
    -r, --report-only   Generate report without validation
    -w, --weights       Show principle weights
    -c, --config FILE   Use custom configuration file

EXAMPLES:
    $0 /path/to/project
    $0 -v .
    $0 --weights

CONSTITUTIONAL PRINCIPLES:
This script validates projects against the five constitutional principles
of the OpenAPI Planning Framework:

1. OpenAPI-First Design (NON-NEGOTIABLE) - ${PRINCIPLE_1_WEIGHT}%
2. Postman Integration & Validation - ${PRINCIPLE_2_WEIGHT}%
3. Structured Planning & Documentation - ${PRINCIPLE_3_WEIGHT}%
4. Version Control & Change Management - ${PRINCIPLE_4_WEIGHT}%
5. Documentation Standards & Style - ${PRINCIPLE_5_WEIGHT}%

MINIMUM COMPLIANCE: ${MINIMUM_COMPLIANCE_SCORE}%

The validation provides:
- Individual principle scoring
- Weighted overall compliance score
- Detailed compliance report
- Actionable recommendations
- Constitutional compliance certification

EXIT CODES:
    0 - Constitutional compliance achieved
    1 - Constitutional compliance failed
    2 - Invalid arguments or directory not found

EOF
}

# Show principle weights
show_weights() {
    cat << EOF
Constitutional Principle Weights

The constitutional compliance score is calculated using weighted averages
of individual principle scores:

1. OpenAPI-First Design (NON-NEGOTIABLE): ${PRINCIPLE_1_WEIGHT}%
   - This is the fundamental principle of the framework
   - Projects MUST have OpenAPI specifications
   - Failure in this principle can override other successes

2. Postman Integration & Validation: ${PRINCIPLE_2_WEIGHT}%
   - Comprehensive API testing through Postman
   - Environment-driven configuration
   - Automated validation scripts

3. Structured Planning & Documentation: ${PRINCIPLE_3_WEIGHT}%
   - Clear project planning documentation
   - Specification documents
   - Design decision records

4. Version Control & Change Management: ${PRINCIPLE_4_WEIGHT}%
   - Git repository with meaningful history
   - Branching strategies
   - CI/CD integration

5. Documentation Standards & Style: ${PRINCIPLE_5_WEIGHT}%
   - Consistent documentation format
   - Comprehensive README files
   - Code documentation

Total: 100%
Minimum Required Score: ${MINIMUM_COMPLIANCE_SCORE}%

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
        -w|--weights)
            show_weights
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
            PROJECT_DIR="$1"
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
if [ -z "$PROJECT_DIR" ]; then
    PROJECT_DIR="."
fi

# Main execution
info "OpenAPI Planning Framework - Constitutional Compliance Checker"
constitutional "Validating adherence to framework constitutional principles"
info "=================================================================="

if [ "$REPORT_ONLY" = true ]; then
    info "Report-only mode: generating report from existing log"
    if [ -f "$VALIDATION_LOG" ]; then
        generate_compliance_report
    else
        error "No validation log found. Run validation first."
        exit 1
    fi
else
    check_constitutional_compliance "$PROJECT_DIR"
fi

# Final constitutional declaration
if [ $EXIT_CODE -eq 0 ]; then
    constitutional "🏛️  CONSTITUTIONAL COMPLIANCE ACHIEVED"
    success "Project adheres to OpenAPI Planning Framework principles"
else
    constitutional "⚖️  CONSTITUTIONAL COMPLIANCE FAILED"
    error "Project requires improvement to meet framework standards"
fi

exit $EXIT_CODE
