class Item < ApplicationRecord
  # Optional: make status an enum (string-backed)
  # enum status: { pending: "pending", queued: "queued", done: "done", failed: "failed" }

  # Normalize: if caller says "pending", we immediately show "queued"
  before_validation :normalize_status

  # Auto-enqueue AFTER the DB commit actually succeeds
  after_commit :enqueue_if_just_queued, on: :create
  after_commit :enqueue_if_just_queued_on_update, on: :update

  private

  def normalize_status
    self.status = "queued" if status == "pending"
  end

  def enqueue_if_just_queued
    ProcessItemJob.perform_async(id) if status == "queued"
  end

  def enqueue_if_just_queued_on_update
    if saved_change_to_status? && status == "queued"
      ProcessItemJob.perform_async(id)
    end
  end
end
