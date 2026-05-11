class SelectionsController < ApplicationController
  rescue_from Selections::Create::LateSelectionError, with: :render_forbidden
  rescue_from Selections::Create::ForbiddenSelectionError, with: :render_forbidden

  def index
    entry = Entry.find(params[:entry_id])
    selections = entry.selections.includes(:gameweek, :team, :match).order(:gameweek_number)

    render json: selections.map { |selection| serialize_selection(selection) }, status: :ok
  end

  def create
    entry = Entry.find(params[:entry_id])
    gameweek = Gameweek.find(selection_params[:gameweek_id])
    match = Match.find(selection_params[:match_id])
    team = Team.find(selection_params[:team_id])

    Selections::Create.new(
      entry: entry,
      gameweek: gameweek,
      team: team,
      match: match
    ).call

    respond_to do |format|
      format.json do
        selection = entry.selections.order(created_at: :desc).first
        render json: serialize_selection(selection), status: :created
      end
      format.turbo_stream do
        flash.now[:notice] = "Selection submitted successfully"
        render turbo_stream: turbo_stream.replace("flash", partial: "shared/flash")
      end
      format.html do
        redirect_to competition_path, notice: "Selection submitted successfully"
      end
    end
  end

  private

  def selection_params
    params.require(:selection).permit(:gameweek_id, :match_id, :team_id)
  end

  def render_forbidden(error)
    render json: { error: "forbidden", message: error.message }, status: :forbidden
  end

  def serialize_selection(selection)
    {
      id: selection.id,
      entry_id: selection.entry_id,
      gameweek_id: selection.gameweek_id,
      match_id: selection.match_id,
      team_id: selection.team_id,
      gameweek_number: selection.gameweek_number,
      outcome: selection.outcome,
      processed_at: selection.processed_at,
      created_at: selection.created_at
    }
  end
end
