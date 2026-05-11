class GameweekResultsWorker
  include Sidekiq::Worker

  sidekiq_options queue: :default, retry: 5

  def perform(gameweek_id)
    gameweek = Gameweek.find(gameweek_id)

    Matches::PollResults.new(gameweek: gameweek).call

    return if gameweek.matches.where(result_status: :pending).exists?

    Competitions::EvaluateGameweek.new(gameweek: gameweek).call
  rescue ActiveRecord::RecordNotFound
    Rails.logger.warn("GameweekResultsWorker: gameweek #{gameweek_id} not found")
  end
end
