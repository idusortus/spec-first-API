# Implementation Plan: OpenAPI Planning Framework

**Branch**: `001-build-or-define` | **Date**: 2025-09-05 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/001-build-or-define/spec.md`

## Execution Flow (/plan command scope)
```
1. Load feature spec from Input path
   → If not found: ERROR "No feature spec at {path}"
2. Fill Technical Context (scan for NEEDS CLARIFICATION)
   → Detect Project Type from context (web=frontend+backend, mobile=app+api)
   → Set Structure Decision based on project type
3. Evaluate Constitution Check section below
   → If violations exist: Document in Complexity Tracking
   → If no justification possible: ERROR "Simplify approach first"
   → Update Progress Tracking: Initial Constitution Check
4. Execute Phase 0 → research.md
   → If NEEDS CLARIFICATION remain: ERROR "Resolve unknowns"
5. Execute Phase 1 → contracts, data-model.md, quickstart.md, agent-specific template file (e.g., `CLAUDE.md` for Claude Code, `.github/copilot-instructions.md` for GitHub Copilot, or `GEMINI.md` for Gemini CLI).
6. Re-evaluate Constitution Check section
   → If new violations: Refactor design, return to Phase 1
   → Update Progress Tracking: Post-Design Constitution Check
7. Plan Phase 2 → Describe task generation approach (DO NOT create tasks.md)
8. STOP - Ready for /tasks command
```

**IMPORTANT**: The /plan command STOPS at step 7. Phases 2-4 are executed by other commands:
- Phase 2: /tasks command creates tasks.md
- Phase 3-4: Implementation execution (manual or via tools)

## Summary
Create a comprehensive framework to assist development teams in planning OpenAPI specifications using an API-first approach. The framework will include structured templates, Postman integration, automated testing capabilities, and complete workflow documentation. Focus on deliverables: Postman artifacts (collections, tests, environments) and supporting documentation that enables teams to design, validate, and document APIs before implementation.

## Technical Context
**Language/Version**: Documentation/Templates (YAML, JSON, Markdown) - no programming language needed  
**Primary Dependencies**: OpenAPI 3.x specification, Postman Platform, JSON Schema validation  
**Storage**: File-based templates and examples (Git repository)  
**Testing**: Postman test collections, OpenAPI validation tools  
**Target Platform**: Cross-platform (any OS supporting Postman and text editors)
**Project Type**: Documentation framework (templates + examples)  
**Performance Goals**: Framework usability - teams can create complete API specs in 1-2 days  
**Constraints**: Technology-agnostic output, must align with Constitution principles  
**Scale/Scope**: Framework supports APIs with 10-50 endpoints, teams of 2-10 developers  
**User Context**: Deliverables should be Postman artifacts and documents per user requirements

## Constitution Check
*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

**Simplicity**:
- Projects: 1 (framework documentation project)
- Using framework directly? Yes (direct templates, no wrapper abstractions)
- Single data model? Yes (OpenAPI spec + Postman collections as core entities)
- Avoiding patterns? Yes (no complex abstractions, direct template usage)

**Architecture**:
- EVERY feature as library? N/A (documentation framework, not code libraries)
- Libraries listed: N/A (template-based framework)
- CLI per library: N/A (framework provides templates for manual/tool usage)
- Library docs: Documentation will follow structured format for AI/human consumption

**Testing (NON-NEGOTIABLE)**:
- RED-GREEN-Refactor cycle enforced? Modified for documentation: Template→Test→Refine
- Git commits show tests before implementation? Will show validation before finalization
- Order: Contract→Integration→E2E→Unit strictly followed? Adapted: Schema→Collection→Workflow→Components
- Real dependencies used? Yes (actual Postman, actual OpenAPI validation)
- Integration tests for: Template completeness, workflow validation, cross-platform compatibility
- FORBIDDEN: Publishing templates without validation, skipping review phase

**Observability**:
- Structured logging included? N/A (documentation project)
- Frontend logs → backend? N/A
- Error context sufficient? Validation errors clearly documented

**Versioning**:
- Version number assigned? 1.0.0 (initial framework release)
- BUILD increments on every change? Yes
- Breaking changes handled? Template versioning with migration guides
- Template compatibility maintained

## Project Structure

### Documentation (this feature)
```
specs/001-build-or-define/
├── plan.md              # This file (/plan command output)
├── research.md          # Phase 0 output (/plan command)
├── data-model.md        # Phase 1 output (/plan command)
├── quickstart.md        # Phase 1 output (/plan command)
├── contracts/           # Phase 1 output (/plan command)
└── tasks.md             # Phase 2 output (/tasks command - NOT created by /plan)
```

### Framework Structure (repository root)
```
# Framework organization for templates and examples
framework/
├── templates/           # Core templates for OpenAPI planning
│   ├── openapi-template.yaml
│   ├── postman-collection-template.json
│   ├── api-planning-canvas.md
│   ├── design-decisions.md
│   └── environment-configs/
├── examples/            # Complete reference implementations
│   ├── sample-api/
│   │   ├── openapi.yaml
│   │   ├── postman-collection.json
│   │   └── documentation/
│   └── workflow-demo/
├── validation/          # Testing and compliance tools
│   ├── openapi-validation.md
│   ├── postman-validation.md
│   └── constitution-compliance.md
└── docs/               # User guides and documentation
    ├── workflow-guide.md
    ├── template-guide.md
    └── best-practices.md
```

**Structure Decision**: Single project structure focused on framework deliverables (templates, examples, documentation)
# Option 1: Single project (DEFAULT)
src/
├── models/
├── services/
├── cli/
└── lib/

tests/
├── contract/
├── integration/
└── unit/

# Option 2: Web application (when "frontend" + "backend" detected)
backend/
├── src/
│   ├── models/
│   ├── services/
│   └── api/
└── tests/

frontend/
├── src/
│   ├── components/
│   ├── pages/
│   └── services/
└── tests/

# Option 3: Mobile + API (when "iOS/Android" detected)
api/
└── [same as backend above]

ios/ or android/
└── [platform-specific structure]
```

**Structure Decision**: Single project structure focused on framework deliverables (templates, examples, documentation)

## Phase 0: Outline & Research ✓ COMPLETE
Research completed and documented in `research.md`. Key findings:

1. **OpenAPI 3.x Best Practices**: Use OpenAPI 3.1+ with comprehensive examples and business context integration
2. **Postman Collection Patterns**: Parent/child structure with environment-driven configuration  
3. **Validation Tool Integration**: Multi-layered approach using Spectral + Postman + manual checklists
4. **Template Structure**: Modular approach with inheritance and composition patterns
5. **Documentation Standards**: Structured markdown with embedded examples for AI/human dual audience
6. **Environment Management**: Variable templates with inheritance hierarchy

All technical unknowns resolved. No NEEDS CLARIFICATION items remaining.

**Output**: ✓ research.md created with all decisions documented

## Phase 1: Design & Contracts ✓ COMPLETE
Design artifacts created based on research findings:

1. **Data Model Created** → `data-model.md`:
   - 5 core entities: OpenAPI Specification, Postman Collection, Planning Template, Validation Artifact, Example Implementation
   - Entity relationships and state transitions defined
   - Business context integration specified

2. **API Contracts Generated** → `/contracts/`:
   - Template Management API contracts (template-contracts.yaml)
   - Postman Integration API contracts (postman-contracts.yaml)
   - Meta-contracts for framework management operations
   - REST patterns with comprehensive error handling

3. **Test Scenarios Extracted** → `quickstart.md`:
   - Complete workflow validation using e-commerce API scenario
   - 5-phase testing approach with validation checkpoints
   - Expected duration: 2-3 hours for end-to-end validation
   - Success criteria clearly defined

4. **Framework Structure Defined**:
   - Templates directory for core planning artifacts
   - Examples directory for reference implementations
   - Validation directory for quality assurance tools
   - Documentation directory for user guides

**Output**: ✓ data-model.md, ✓ contracts/ directory, ✓ quickstart.md created
   - Run `/scripts/update-agent-context.sh [claude|gemini|copilot]` for your AI assistant
   - If exists: Add only NEW tech from current plan
   - Preserve manual additions between markers
   - Update recent changes (keep last 3)
   - Keep under 150 lines for token efficiency
   - Output to repository root

**Output**: data-model.md, /contracts/*, failing tests, quickstart.md, agent-specific file

## Phase 2: Task Planning Approach ✓ PLANNED
*This section describes what the /tasks command will do - DO NOT execute during /plan*

**Task Generation Strategy**:
- Framework deliverables organized into logical task groups
- Templates can be developed in parallel (different files)
- Examples depend on templates (dependency order)
- Documentation follows iterative refinement approach
- Validation tasks ensure quality gates

**Task Categories**:
1. **Setup Tasks**: Framework structure, documentation organization
2. **Template Tasks [P]**: Core templates (OpenAPI, Postman, planning) - parallel execution
3. **Validation Tasks [P]**: Quality assurance tools and checklists - parallel execution  
4. **Example Tasks**: Reference implementation demonstrating framework usage
5. **Documentation Tasks [P]**: User guides and workflow documentation - parallel execution
6. **Quality Tasks**: Cross-validation and framework testing

**Ordering Strategy**:
- Setup before all other phases
- Templates before examples (examples depend on templates)
- Validation tools can be developed in parallel with templates
- Documentation can be developed in parallel with examples
- Quality assurance after all components exist

**Parallel Execution**:
- Template creation tasks (different files, no dependencies)
- Validation tool development (independent components)
- Documentation writing (separate guides)
- Mark [P] for truly independent tasks

**Estimated Output**: 25-30 numbered, ordered tasks focusing on Postman artifacts and supporting documentation per user requirements

**IMPORTANT**: This phase is executed by the /tasks command, NOT by /plan

## Phase 3+: Future Implementation
*These phases are beyond the scope of the /plan command*

**Phase 3**: Task execution (/tasks command creates tasks.md)  
**Phase 4**: Implementation (execute tasks.md following constitutional principles)  
**Phase 5**: Validation (run tests, execute quickstart.md, performance validation)

## Complexity Tracking
*No constitutional violations identified - framework follows simplified approach*

No complexity deviations documented. Framework adheres to constitutional principles:
- Single project structure (documentation framework)
- Direct template usage without abstractions
- Modified TDD approach appropriate for documentation deliverables
- Technology-agnostic design maintained throughout

## Progress Tracking
*This checklist is updated during execution flow*

**Phase Status**:
- [x] Phase 0: Research complete (/plan command) ✓
- [x] Phase 1: Design complete (/plan command) ✓
- [x] Phase 2: Task planning complete (/plan command - describe approach only) ✓
- [ ] Phase 3: Tasks generated (/tasks command)
- [ ] Phase 4: Implementation complete
- [ ] Phase 5: Validation passed

**Gate Status**:
- [x] Initial Constitution Check: PASS ✓
- [x] Post-Design Constitution Check: PASS ✓
- [x] All NEEDS CLARIFICATION resolved ✓
- [x] Complexity deviations documented: N/A (no deviations) ✓

**Deliverables Created**:
- [x] research.md - Technical decisions and best practices ✓
- [x] data-model.md - Framework entities and relationships ✓
- [x] contracts/ - API contracts for framework management ✓
- [x] quickstart.md - End-to-end validation workflow ✓

---
*Based on Constitution v2.1.1 - See `/memory/constitution.md`*