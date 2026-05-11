module Competitions
  class EvaluateGameweek
    class IncompleteResultsError < StandardError; end

    def initialize(gameweek:)
      @gameweek = gameweek
      @season = gameweek.season
    end

    def call
      ActiveRecord::Base.transaction do
        gameweek.lock!
        season.lock!

        return result(:already_evaluated) if gameweek.evaluation_state_evaluated?

        ensure_all_results_finalized!
        process_active_entries!
        close_season_if_terminal!

        gameweek.update!(evaluation_state: :evaluated, evaluated_at: Time.current)
      end

      season.broadcast_dashboard_refresh!

      result(:evaluated)
    end

    private

    attr_reader :gameweek, :season

    def ensure_all_results_finalized!
      return unless gameweek.matches.where.not(result_status: Match.result_statuses[:finalized]).exists?

      raise IncompleteResultsError, "cannot evaluate while matches are pending"
    end

    def process_active_entries!
      season.entries.currently_active.find_each do |entry|
        selection = entry.selections.find_by(gameweek_id: gameweek.id)

        if selection.nil?
          entry.eliminate!(gameweek: gameweek, reason: "no_selection")
          next
        end

        apply_selection_outcome!(entry, selection)
      end
    end

    def apply_selection_outcome!(entry, selection)
      outcome = selection.match.team_result(selection.team_id)

      case outcome
      when :win
        selection.update!(outcome: :progressed, processed_at: Time.current)
      when :draw, :loss
        selection.update!(outcome: :eliminated, processed_at: Time.current)
        entry.eliminate!(gameweek: gameweek, reason: outcome.to_s)
      else
        raise IncompleteResultsError, "selection outcome is not final"
      end
    end

    def close_season_if_terminal!
      active_entries = season.entries.currently_active.to_a

      if active_entries.count == 1
        winner = active_entries.first
        winner.mark_winner!
        season.update!(status: :finished, winner_entry: winner)
      elsif active_entries.empty?
        season.update!(status: :wiped_out, winner_entry: nil)
      end
    end

    def result(state)
      {
        state: state,
        season_id: season.id,
        gameweek_id: gameweek.id
      }
    end
  end
end
