require 'minitest/autorun'
require_relative 'solve'

class SolveTest < Minitest::Test
  def test_sums_fewest_instructions_of_all_barcodes
    assert_equal 16, part1("rgbrgbrgbr\n?rv\no??v???y\n??bg?v??\n??b?????\n???\n")
  end

  def test_joins_all_lines_into_one_barcode
    text = "rro??\n?g\n?g???\n??r?????\n??g?\n??\nyy?v?o\n???v\nb?g??\n?y??v?or\n????r?o\n??\n?????\n?r??v?r\n"

    assert_equal 16, part2(text)
  end

  def test_finds_fewest_instructions
    lengths = %w[rgbrgbrgbr ?rv o??v???y ??bg?v?? ??b????? ???]
                .map { |barcode| fewest_instructions(barcode) }

    assert_equal [3, 2, 5, 4, 1, 1], lengths
  end

  def test_prints_barcode_whose_slots_agree
    assert printable_with?(2, %w[r g ? g r])
  end

  def test_cannot_print_barcode_with_clashing_slot
    refute printable_with?(2, %w[r g ? g g])
  end

  def test_collects_colors_of_one_slot
    assert_equal %w[a c e], slot_colors(%w[a b c d e], 0, 2)
  end

  def test_accepts_one_color_and_unknowns
    assert one_color?(['r', '?', 'r'])
  end

  def test_rejects_two_colors
    refute one_color?(%w[r ? g])
  end

  def test_parses_one_barcode_per_line
    assert_equal %w[rg ?b], parse("rg\n?b\n")
  end
end
