# frozen_string_literal: true

require 'test_helper'

class CategoryTest < ActiveSupport::TestCase
  test 'validates presence and case-insensitive uniqueness of name' do
    Category.create!(name: 'Google AI Studio', description: 'Prototyping with Gemini models.')

    blank_cat = Category.new(name: '   ')
    assert_not blank_cat.valid?
    assert_includes blank_cat.errors[:name], "can't be blank"

    duplicate = Category.new(name: 'google ai studio')
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:name], 'has already been taken'
  end

  test 'allows description up to 50 words and rejects 51 words' do
    fifty_words = Array.new(50, 'word').join(' ')
    valid_cat = Category.new(name: 'Antigravity', description: fifty_words)
    assert valid_cat.valid?
    assert_equal 50, valid_cat.description_word_count

    fifty_one_words = Array.new(51, 'word').join(' ')
    invalid_cat = Category.new(name: 'Too Long', description: fifty_one_words)
    assert_not invalid_cat.valid?
    assert_match(/50 words or fewer/i, invalid_cat.errors[:description].first)
  end

  test 'supports search and alphabetical ordering' do
    c2 = Category.create!(name: 'Google AI Studio', description: 'Gemini prototyping workspace.')
    c1 = Category.create!(name: 'Antigravity', description: 'Agentic coding IDE.')

    assert_equal [c1, c2], Category.ordered.to_a
    assert_equal [c1], Category.search('agentic').to_a
    assert_equal [c2], Category.search('studio').to_a
  end
end
