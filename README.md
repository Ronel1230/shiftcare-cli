# ShiftCare CLI

A Ruby command-line application to manage and query client data from a JSON dataset.  

This project was created as a technical challenge. It allows you to:

- 🔍 **Search clients** by partial name match
- 📧 **Find duplicate emails** across clients
- ✅ Run **automated tests** (RSpec) including edge cases and negative scenarios

---

## 📂 Project Structure

shiftcare-cli/
├── bin/
│ └── shiftcare # CLI entry point
├── lib/
│ └── client_manager.rb # Core business logic
├── spec/
│ └── client_manager_spec.rb # Unit tests (RSpec)
├── clients.json # Example dataset
├── Gemfile # Dependencies
└── README.md # This file

---

## ⚙️ Setup Instructions

### 1. Install Ruby
Make sure you have Ruby installed. Check version:
```bash
ruby -v
```
If not installed, download from Ruby Installer for Windows.

### 2. Install Bundler

Bundler manages project gems:
```bash
gem install bundler
```

### 3. Install Dependencies
From the project root:
```bash
bundle install
```
This installs rspec (for testing) and any other gems listed in Gemfile.

---

## 🚀 Usage
### 1. Search Clients
Search clients by partial name (case-insensitive):

```bash
ruby bin/shiftcare search john
```
Example output:
```bash
Found 2 matching clients:
 - 101: John Doe
 - 202: Alice Johnson
```

### 2. Find Duplicate Emails
List all clients sharing the same email:
```bash
ruby bin/shiftcare duplicates
```
Example output:
```
Duplicate emails found:
test@example.com:
  - 101: John Doe
  - 105: Jane Doe
```

---

### 🧪 Running Tests
Run all tests:
```bash
rspec
```
Run specific test file:
```bash
rspec spec/client_manager_spec.rb
```
Run with detailed output:

```bash
rspec --format documentation
```
---
## More Thinking
🔹 How I would enhance or refactor the architecture

   * Introduce a service layer to separate CLI logic from business  logic, making the codebase easier to extend (e.g., swap CLI with REST API later).
   *  Use dependency injection for JSON parsing and data access, improving testability.
   *  Add error handling and logging for malformed JSON, empty queries, or missing fields.
   *  Modularize commands into separate classes (e.g., SearchCommand, DuplicatesCommand) for better maintainability.

🔹 Features or improvements I would prioritise next

   * Dynamic search: allow users to choose which field to search (e.g., name, email, phone).
   *  Configurable input: accept any JSON file as input, not just the provided dataset.
   * REST API layer: expose the same functionality over HTTP (e.g., GET /query?q=foo).
   * Scalability: support larger datasets by streaming JSON parsing or using a lightweight database (e.g., SQLite or Postgres).
   * User experience: add colored CLI output and clearer error messages.
