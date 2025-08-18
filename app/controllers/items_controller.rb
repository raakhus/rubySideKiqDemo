# app/controllers/items_controller.rb
class ItemsController < ApplicationController

  def index
    items = Item.order(created_at: :desc)
    items = items.where(status: params[:status]) if params[:status].present?
    render json: items
  end

  def create
    status = params[:status].presence || "pending"
    item = Item.create!(name: params[:name], status: status)
    render json: item, status: :created
  end

  def queue
    item = Item.find(params[:id])
    item.update!(status: "queued")
    ProcessItemJob.perform_async(item.id)
    render json: item
  end

  def fanout
    FanoutItemsJob.perform_async((params[:batch] || 100).to_i)
    render json: { enqueued_via: "FanoutItemsJob" }
  end
end