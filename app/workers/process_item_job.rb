# frozen_string_literal: true
class ProcessItemJob
  include Sidekiq::Job
  sidekiq_options queue: :items, retry: 5

  def perform(item_id)
    item = Item.find_by(id: item_id)
    return unless item
    return if item.status == "done"

    # simulate work
    sleep 10

    item.update!(status: "done")
  end
end
