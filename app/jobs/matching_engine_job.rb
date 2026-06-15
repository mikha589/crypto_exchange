class MatchingEngineJob < ApplicationJob
  queue_as :default

  def perform(order_id)
    MatchingEngine.process(order_id)
  end
end
