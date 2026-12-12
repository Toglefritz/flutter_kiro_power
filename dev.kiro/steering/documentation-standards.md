---
name: documentation-standards
description: General documentation principles that apply to code in every language. Use when writing, editing, or reviewing any code, to decide what must be documented, the documentation quality standards, and the review checklist. Language-specific syntax and examples are in the documentation-standards-dart, -typescript, and -sql documents.
inclusion: auto
---

# Documentation Standards

## Philosophy

Documentation is not optional. It is a critical component of code quality and long-term sustainability. Every piece of code must be thoroughly documented with the assumption that another developer will need to understand, maintain, and extend the work.

**Core Principle**: Code without proper documentation is incomplete code.

## Universal Documentation Requirements

### Mandatory Documentation for ALL Code Entities

Every single code entity across the entire codebase must include documentation:

- **Classes and Interfaces**: Purpose, usage patterns, and relationships
- **Functions and Methods**: Parameters, return values, side effects, and examples
- **Fields and Properties**: Purpose, expected values, and constraints
- **Enums and Constants**: Meaning and usage context
- **Type Definitions**: Structure and intended use cases
- **Configuration Objects**: All properties and their effects
- **API Endpoints**: Request/response formats and behavior
- **Database Schemas**: Table purposes and field meanings
- **Environment Variables**: Purpose and expected values

## Language-Specific Documentation Standards

Each language has its own document with the comment syntax and examples:

- Dart and Flutter: `documentation-standards-dart.md`
- TypeScript and Node.js: `documentation-standards-typescript.md`
- SQL: `documentation-standards-sql.md`

## Enforcement and Quality Assurance

### Documentation Review Checklist

Before any code is considered complete, verify:

- [ ] Every class has a comprehensive doc comment with purpose and usage
- [ ] Every public method has parameter and return value documentation
- [ ] Every field/property has a clear description of its purpose
- [ ] Complex algorithms include step-by-step explanations
- [ ] Error conditions and exceptions are documented
- [ ] Examples are provided for non-trivial usage patterns
- [ ] Dependencies and relationships are clearly explained
- [ ] Performance characteristics are noted where relevant
- [ ] Thread safety and concurrency considerations are documented
- [ ] Deprecation notices include migration guidance

### Documentation Quality Standards

Documentation must be:

1. **Accurate**: Reflects the actual behavior of the code
2. **Complete**: Covers all public interfaces and important private methods
3. **Clear**: Written in plain language accessible to other developers
4. **Consistent**: Follows established patterns and terminology
5. **Maintainable**: Updated whenever code changes
6. **Actionable**: Provides concrete guidance for usage and troubleshooting

### Automated Documentation Validation

All documentation should be validated through:

- Linting tools that enforce documentation coverage
- Automated checks for outdated documentation
- Integration with CI/CD pipelines to prevent undocumented code
- Regular documentation audits and quality reviews

Remember: **Undocumented code is incomplete code.** Every line of code must include appropriate documentation that enables future developers to understand, maintain, and extend the system effectively.
