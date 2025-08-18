# frozen_string_literal: true
class FanoutItemsJob
  include Sidekiq::Job
  sidekiq_options queue: :maintenance, retry: 1

  def perform(batch = 100)
    batch = batch.to_i.clamp(1, 10_000)

    ids = []
    Item.transaction do
      items = Item.where(status: "pending").limit(batch).lock("FOR UPDATE SKIP LOCKED")
      return if items.empty?

      ids = items.pluck(:id)
      Item.where(id: ids).update_all(status: "queued", updated_at: Time.current)
    end

    args = ids.map { |id| [id] }
    Sidekiq::Client.push_bulk("class" => ProcessItemJob, "queue" => "items", "args" => args)
  end
end
