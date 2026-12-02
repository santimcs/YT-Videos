# frozen_string_literal: true

class CategoriesController < ApplicationController
  before_action :set_category, only: %i[show edit update destroy]

  def index
    @q = params[:q].to_s.strip
    @categories = Category.search(@q).ordered
    @total_count = Category.count
  end

  def show; end

  def new
    @category = Category.new
  end

  def create
    @category = Category.new(category_params)
    if @category.save
      redirect_to @category, notice: "Category '#{@category.name}' created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @category.update(category_params)
      redirect_to @category, notice: "Category '#{@category.name}' updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    name = @category.name
    @category.destroy!
    redirect_to categories_path, notice: "Category '#{name}' permanently deleted."
  end

  private

  def set_category
    @category = Category.find(params[:id])
  end

  def category_params
    params.require(:category).permit(:name, :description)
  end
end
