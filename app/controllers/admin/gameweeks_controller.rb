module Admin
  class GameweeksController < ApplicationController
    rescue_from Competitions::EvaluateGameweek::IncompleteResultsError, with: :render_unprocessable

    def evaluate
      gameweek = Gameweek.find(params[:id])
      result = Competitions::EvaluateGameweek.new(gameweek: gameweek).call

      render json: result, status: :ok
    end

    private

    def render_unprocessable(error)
      render json: { error: "incomplete_results", message: error.message }, status: :unprocessable_entity
    end
  end
end
