require 'minitest/autorun'
require_relative 'solve'

class SolveTest < Minitest::Test
  EXAMPLE = "Seed: abcde\nPassword start: 60\nPassword length: 8\n".freeze

  def test_part1
    assert_equal 'dceacbed', part1(EXAMPLE)
  end

  def test_part2
    assert_equal 'edebcaac', part2(EXAMPLE)
  end

  def test_password_reads_letters_from_the_start_position
    assert_equal 'dceacbed', password('abcde', 60, 8)
  end

  def test_letter_at_reads_the_seed_directly
    assert_equal 'c', letter_at('abcde', 3)
  end

  def test_letter_at_follows_reversed_steps
    assert_equal 'abcdeacbedc'.chars, (1..11).map { |i| letter_at('abcde', i) }
  end

  def test_source_position_points_to_the_copied_letter
    assert_equal 1, source_position(5, 6)
    assert_equal 3, source_position(5, 7)
    assert_equal 2, source_position(5, 8)
  end

  def test_step_number_finds_the_step_that_wrote_the_position
    assert_equal [1, 2, 2, 3, 3, 3], (6..11).map { |i| step_number(5, i) }
  end

  def test_parse
    assert_equal ['abcde', 60, 8], parse(EXAMPLE)
  end
end
