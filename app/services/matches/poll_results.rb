module Matches
  class PollResults
    def initialize(gameweek:, provider: Providers::ScoreProvider.new)
      @gameweek = gameweek
      @provider = provider
    end

    def call
      updated_match_ids = []

      gameweek.matches.where(result_status: :pending).find_each do |match|
        payload = provider.fetch(match: match)
        next if payload.blank?
        next unless payload.key?(:home_score) && payload.key?(:away_score)

        match.update!(
          home_score: payload[:home_score],
          away_score: payload[:away_score],
          result_status: :finalized
        )

        updated_match_ids << match.id
      end

      updated_match_ids
    end

    private

    attr_reader :gameweek, :provider
  end
end
