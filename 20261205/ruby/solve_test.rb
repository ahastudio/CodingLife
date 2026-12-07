require 'minitest/autorun'
require_relative 'solve'

class SolveTest < Minitest::Test
  EXAMPLE = '[9] [*9] [/2] [1->9] [oct] [bksp]'.freeze

  def test_sums_numbers_reachable_in_three_presses
    assert_equal 4268, part1(EXAMPLE)
  end

  def test_sums_every_number_reachable_on_a_four_digit_display
    assert_equal 35_332_647, part2(EXAMPLE)
  end

  def test_finds_numbers_reachable_in_at_most_the_given_presses
    expected = [0, 1, 2, 4, 5, 8, 9, 11, 13, 36, 40, 49, 81, 89, 99,
                119, 121, 143, 729, 819, 891, 999]

    assert_equal expected, reachable(buttons(EXAMPLE), 3).sort
  end

  def test_reaches_only_zero_without_presses
    assert_equal Set[0], reachable(buttons(EXAMPLE), 0)
  end

  def test_ignores_buttons_that_overflow_the_display
    on_display = reachable_on_display(buttons('[4096] [*2]'))

    assert_equal Set[0, 4096, 8192], on_display
  end

  def test_explores_the_fresh_values_of_one_step
    seen, frontier = explore(buttons('[4096] [*2]'), Set[0, 4096], Set[4096])

    assert_equal [Set[0, 4096, 8192], Set[8192]], [seen, frontier]
  end

  def test_keeps_only_values_that_fit_on_the_display
    assert_equal Set[9999], on_display([9999, 10_000, 123_456])
  end

  def test_turns_each_label_into_a_button_that_changes_a_value
    presses = [[9, '9'], [5, '*9'], [9, '/2'], [1, '1->9'], [9, 'oct'],
               [9, 'bksp']]
    results = presses.map { |value, label| button(label).call(value) }

    assert_equal [99, 45, 4, 9, 11, 0], results
  end

  def test_reads_buttons_in_brackets
    values = buttons("[9] [*9]\n[1->9] [oct]").map { |button| button.call(5) }

    assert_equal [59, 45, 5, 5], values
  end

  def test_parses_button_into_operation_and_numbers
    assert_equal [:replace_digit, [1, 9]], parse_button('1->9')
  end

  def test_appends_digits
    assert_equal [9, 123], [append_digits(0, 9), append_digits(12, 3)]
  end

  def test_multiplies_and_divides
    results = [multiply(123, 11), divide(118, 7), divide(16, 7)]

    assert_equal [1353, 16, 2], results
  end

  def test_replaces_every_instance_of_a_digit
    assert_equal [808, 8], [replace_digit(101, 1, 8), replace_digit(0, 0, 8)]
  end

  def test_converts_to_octal
    assert_equal [173, 255], [to_octal(123), to_octal(173)]
  end

  def test_drops_last_digit
    results = [26, 2, 0].map { |value| drop_last_digit(value) }

    assert_equal [2, 0, 0], results
  end
end
