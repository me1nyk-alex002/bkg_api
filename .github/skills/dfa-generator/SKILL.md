---
name: dfa-generator
description: 'Generate comprehensive Design First Approach (DFA) documentation consistent with the COAX DFA methodology. Use when asked to "design a feature", "create technical specs", "start a DFA", "create dfa", or "plan architecture". Uses the bundled dfa_template.md to structure the output.'
---

# Design First Approach (DFA) Generator

This skill helps you generate Design First Approach (DFA) documentation based on the COAX DFA methodology. It uses the bundled `dfa_template.md` to structure the output, ensuring all critical aspects of software design are considered before coding begins.

## When to Use This Skill

- User asks to "design a feature", "create a DFA", "draft technical specs", or "plan architecture".
- User provides a feature request and needs a structured technical plan.
- User wants to ensure their design follows the COAX DFA standards.

## Bundled Resources

- `assets/dfa_template.md`: The official template for COAX DFA documentation. This file is located in the `assets/` subdirectory.

## Step-by-Step Workflow

1.  **Understand the Request**: Analyze the user's feature request or problem statement. Identify the core business value, goals, and potential technical challenges.
2.  **Read the Template**: Read the bundled `assets/dfa_template.md` file to understand the required structure and sections.
3.  **Gather Information**: If the user's request is vague, ask clarifying questions to fill in the sections of the template (e.g., "What are the non-functional requirements?", "Are there specific security concerns?", "What existing components will be affected?").
4.  **Draft the DFA**: deeply think about the architecture and design.
    - **Feature Description**: Define the Why, Goal, and Challenges.
    - **Non-functional Requirements**: List relevant performance, security, or scalability needs.
    - **Sequence Diagram**: Create a Mermaid sequence diagram illustrating the flow.
    - **Actions**: detailed breakdown of the implementation steps (new classes, methods, API endpoints, etc.).
    - **C4 Diagrams**: If architectural changes are needed, describe them using C4 concepts.
    - **Database Structure**: Define schema changes (new tables, columns, relationships).
    - **API Documentation**: specific endpoints, request/response formats.
    - **Test Coverage**: specific testing requirements.
5.  **Review and Refine**: Ensure the generated DFA is comprehensive, clear, and actionable for developers.

## Usage Instructions

When generating the DFA, always follow the structure of `dfa_template.md`. You can either:
- Create a new file for the user (e.g., `docs/dfa/00X_feature_name.md`).
- Output the content directly in the chat for review.

Start by reading the template to ensure you have the latest structure:
`read_file .github/skills/dfa-generator/assets/dfa_template.md`
