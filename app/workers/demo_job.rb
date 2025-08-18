class DemoJob
  include Sidekiq::Job
  def perform(item_id)
    item = Item.find(item_id)
    Rails.logger.info("Processed item #{item.id}")
  end
end
