require 'set'

PRESSES = 3
DISPLAY_LIMIT = 10**4

PATTERNS = {
  /\A(\d+)\z/ => :append_digits,
  /\A\*(\d+)\z/ => :multiply,
  %r{\A/(\d+)\z} => :divide,
  /\A(\d)->(\d)\z/ => :replace_digit,
  /\Aoct\z/ => :to_octal,
  /\Abksp\z/ => :drop_last_digit
}.freeze

def part1(text)
  reachable(buttons(text), PRESSES).sum
end

def part2(text)
  reachable_on_display(buttons(text)).sum
end

def reachable(buttons, presses)
  presses.times.reduce(Set[0]) do |seen, _press|
    seen | successors(seen, buttons)
  end
end

def reachable_on_display(buttons)
  Enumerator.produce([Set[0], Set[0]]) { |state| explore(buttons, *state) }
            .find { |_seen, frontier| frontier.empty? }.first
end

def explore(buttons, seen, frontier)
  fresh = on_display(successors(frontier, buttons)) - seen
  [seen | fresh, fresh]
end

def successors(values, buttons)
  values.flat_map { |value| buttons.map { |button| button.call(value) } }
        .to_set
end

def on_display(values)
  values.select { |value| value < DISPLAY_LIMIT }.to_set
end

def buttons(text)
  text.scan(/\[([^\]]+)\]/).flatten.map { |label| button(label) }
end

def button(label)
  operation, numbers = parse_button(label)
  ->(value) { send(operation, value, *numbers) }
end

def parse_button(label)
  pattern, operation = PATTERNS.find { |regex, _operation| regex.match?(label) }
  [operation, label.match(pattern).captures.map(&:to_i)]
end

def append_digits(value, digits)
  value.zero? ? digits : "#{value}#{digits}".to_i
end

def multiply(value, factor)
  value * factor
end

def divide(value, divisor)
  value / divisor
end

def replace_digit(value, from, to)
  value.to_s.tr(from.to_s, to.to_s).to_i
end

def to_octal(value)
  value.to_s(8).to_i
end

def drop_last_digit(value)
  value / 10
end

if $PROGRAM_NAME == __FILE__
  text = File.read(ARGV[0])
  puts part1(text)
  puts part2(text)
end
