# Select role definitions from explicit requirements. This does not run agents.
class SpecialistSelector
  AGENCY = "https://github.com/msitarzewski/agency-agents"
  COORDINATOR = {
    name: "Software Architect",
    source: "engineering/engineering-software-architect.md"
  }.freeze

  RULES = {
    api_design: {
      name: "Backend Architect",
      source: "engineering/engineering-backend-architect.md",
      reason: "The API contract needs design."
    },
    database_design: {
      name: "Database Optimizer",
      source: "engineering/engineering-database-optimizer.md",
      reason: "The data model and query access paths need review."
    },
    code_review: {
      name: "Code Reviewer",
      source: "engineering/engineering-code-reviewer.md",
      reason: "The implementation needs a correctness and security review."
    },
    requirements_unclear: {
      name: "Product Manager",
      source: "product/product-manager.md",
      reason: "User needs and acceptance criteria need clarification."
    }
  }.freeze

  def self.call(requirements)
    unless requirements.is_a?(Hash) &&
           requirements.keys.all? { |key| key.is_a?(Symbol) } &&
           requirements.keys.sort == RULES.keys.sort &&
           requirements.values.all? { |value| value == true || value == false }
      raise ArgumentError, "Provide a true or false value for each requirement: #{RULES.keys.join(', ')}"
    end

    {
      source_repository: AGENCY,
      coordinator: COORDINATOR,
      specialists: RULES.filter_map do |key, role|
        role if requirements.fetch(key)
      end
    }
  end
end
