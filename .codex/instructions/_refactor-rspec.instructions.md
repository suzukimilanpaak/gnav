---
applyTo: '**/*_spec.rb'
---


## Mocking Risks To Detect During Refactor

- Rule: Use instance_double or class_double for any mock that represents a real class, and prefer real instances for internal collaborators whenever possible.`double` does not detect interface changes reliably and can hide removed or renamed methods.

```ruby
class Foo
  # The method was pre-existed but later removed
  # def bar
  #   return "bar"
  # end
end

class FooUser
  def initialize(foo)
    foo.bar
  end
end

# Rspec ---

describe FooUser do
	it do
	    foo = double("Foo")
	    # This passes
	    expect(foo).to receive(:bar)

	    FooUser.new(bar)
	end
end
```


- Rule: Use expect_any_instance_of or allow_any_instance_of over `instance_double`. `instance_double` can still miss behaviour mismatches when collaborators are fully mocked and never exercised as partial mocks.

```ruby
class Foo
	def bar(bar:)
	    "bar"
	end
end

class FooUser
  def initialize(foo)
    foo.foo
  end
end

# Rspec ---

describe Foo do
	it do
		foo = instance_double(Foo)
	    # This doesn't detect unmatched interface and passes because `foo` is fully mocked
	    expect(foo).to receive(:bar).with(baz: 'baz').and_call_original

	    FooUser.new(foo)
	end

	it do
	    # This fails with `ArgumentError: wrong number of arguments (given 1, expected 0)`
	    # because `foo` is a partial mock.
	    expect_any_instance_of(Foo).to receive(:bar).with(baz: 'baz').and_call_original

	    FooUser.new(foo)
	end
end
```


- Shallow top-level mocks can mask changes in nested service behaviour and response shape.

```ruby
class ProductInstanceHandler
	def update() -> PIResponse
		pi = GetProductInstanceService.new(params[:guid]).call
		# Update pi
	end
end

class GetProductInstanceService
	def call
		local = GetLocalProductInstanceService.new(@guid).call
		local || GetOrgProductInstanceService.new(@guid).call
	end
end

class GetOrgProductInstanceService
	def call
		response = org.product_instances.get(@guid)
		# Struct.new(guid:, business_id:).new(response.guid, response.business_id)
		Struct.new(guid:).new(data.guid)
	end
end

# Rspec ---

describe ProductInstanceHandler do
	describe '#update' do
		subject(:handler) { described_class.new }
		let(:response_data) { Struct.new(:response_data, :guid, :business_id).new(123, 456) }

		before { allow(GetProductInstanceService).to receive(:call).and_return(response_data) }
		it { expect(handler.update).to eq(response_data) }
	end
end
```

Refactor Direction

When a shallow mock is detected during refactoring, always recommend all three actions together and show priority in this order: 2, 1, 3.

1. [Priority 2: highest] Re-check argument shape and keyword compatibility at real call boundaries.
2. [Priority 1: middle] Prefer tests that exercise real behaviour paths over tests that only verify mocked message passing.
3. [Priority 3: lower] When replacing shallow mocks, verify that the spec fails on real interface drift and passes on the intended behaviour.


### File-Level Coverage Validation

- When checking test coverage for a specific source file, do not rely only on results after running the entire suite; run and verify the relevant tests in isolation.
- Example:
  - Source file: `lib/platform_integration/stored_docs_event_state.rb`
  - Related spec: `spec/lib/platform_integration/stored_docs_event_state_spec.rb`
  - Check that coverage reaches 100% based on the isolated spec result.


Source: `~/.copilot/instructions/_refactor-rspec.instructions.md`; copied into this repository for Codex, with British English spelling and prose wrapping adjusted. Repository-specific rules in `AGENTS.md` take precedence over conflicting guidance or illustrative examples.
