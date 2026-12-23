# frozen_string_literal: true

require 'test_helper'

class CategoriesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @category = Category.create!(
      name: 'Google AI Studio',
      description: 'Prototyping environment for Gemini models and prompts.'
    )
  end

  test 'gets index and supports search' do
    get categories_url
    assert_response :success
    assert_includes response.body, 'Google AI Studio'
    assert_equal ['Channels', 'Videos', 'Prompts', 'Categories', 'MP4 Library'],
                 css_select('nav.sidebar-nav a span:nth-of-type(2)').map { |node| node.text.strip }

    get categories_url, params: { q: 'Gemini' }
    assert_response :success
    assert_includes response.body, 'Google AI Studio'

    get categories_url, params: { q: 'nonexistent-topic' }
    assert_response :success
    assert_includes response.body, 'No categories found'
  end

  test 'gets show, new, and edit' do
    get category_url(@category)
    assert_response :success
    assert_includes response.body, 'Prototyping environment'

    get new_category_url
    assert_response :success

    get edit_category_url(@category)
    assert_response :success
  end

  test 'creates a valid category' do
    assert_difference('Category.count', 1) do
      post categories_url, params: {
        category: {
          name: 'Antigravity',
          description: 'Agentic AI development platform and IDE.'
        }
      }
    end

    created = Category.find_by!(name: 'Antigravity')
    assert_redirected_to category_url(created)
  end

  test 'rejects category with description over 50 words' do
    assert_no_difference('Category.count') do
      post categories_url, params: {
        category: {
          name: 'Over Limit',
          description: Array.new(51, 'word').join(' ')
        }
      }
    end

    assert_response :unprocessable_entity
    assert_includes response.body, '50 words or fewer'
  end

  test 'updates and destroys a category' do
    patch category_url(@category), params: {
      category: { description: 'Updated concise summary for Google AI Studio.' }
    }
    assert_redirected_to category_url(@category)
    assert_equal 'Updated concise summary for Google AI Studio.', @category.reload.description

    assert_difference('Category.count', -1) do
      delete category_url(@category)
    end
    assert_redirected_to categories_url
  end

  test 'redirects cleanly when category is missing' do
    get category_url(999_999)
    assert_redirected_to categories_url
    assert_equal 'Category not found (it may have been deleted).', flash[:alert]
  end
end
