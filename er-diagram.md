# CodeCLA – Entity-Relationship Diagram

This diagram models the data of the CodeCLA coding platform: Managers create and manage Challenges, each Challenge has a starting Code definition (with per-language snippets and function input definitions) and a set of TestCases (each with its own FunctionInputValues), and Coders submit Submissions against Challenges.

```mermaid
erDiagram
    MANAGER ||--o{ CHALLENGE : manages
    CHALLENGE ||--|| CODE : "has starting"
    CODE ||--o{ CODE_SNIPPET : "written in"
    CODE ||--o{ FUNCTION_INPUT_DEFINITION : defines
    CHALLENGE ||--o{ TEST_CASE : "is evaluated by"
    TEST_CASE ||--o{ FUNCTION_INPUT_VALUE : provides
    CODER ||--o{ SUBMISSION : submits
    CHALLENGE ||--o{ SUBMISSION : "receives"

    MANAGER {
        int id PK
        string first_name
        string last_name
        string email UK
        string password
        string avatar "optional"
    }

    CODER {
        int id PK
        string first_name
        string last_name
        string email UK
        string password
        string avatar "optional"
        string description "optional"
        float score
    }

    CHALLENGE {
        int id PK
        int manager_id FK
        string title
        string category
        string description "markdown"
        string difficulty "Easy | Moderate | Hard"
    }

    CODE {
        int id PK
        int challenge_id FK, UK
        string function_name
    }

    CODE_SNIPPET {
        int id PK
        int code_id FK
        string language
        string content
    }

    FUNCTION_INPUT_DEFINITION {
        int id PK
        int code_id FK
        string name
        string type
    }

    TEST_CASE {
        int id PK
        int challenge_id FK
        float weight "0 to 1"
        string expected_output
    }

    FUNCTION_INPUT_VALUE {
        int id PK
        int test_case_id FK
        string name
        string value
    }

    SUBMISSION {
        int id PK
        int coder_id FK
        int challenge_id FK
        datetime submission_time
        boolean passed
        float final_score
        string submitted_code
    }
```

## Relationship legend

| Relationship | Cardinality | Meaning |
|---|---|---|
| Manager → Challenge | 1 : N | A Manager manages many Challenges; each Challenge has exactly one Manager. |
| Challenge → Code | 1 : 1 | Each Challenge has exactly one starting Code definition. |
| Code → CodeSnippet | 1 : N | A Code definition has one code snippet per supported language. |
| Code → FunctionInputDefinition | 1 : N | A Code definition declares one or more function arguments. |
| Challenge → TestCase | 1 : N | A Challenge is evaluated by one or more TestCases. |
| TestCase → FunctionInputValue | 1 : N | A TestCase supplies one or more named input values. |
| Coder → Submission | 1 : N | A Coder can create many Submissions. |
| Challenge → Submission | 1 : N | A Challenge can receive many Submissions. |
