require "rails_helper"

RSpec.describe Competitions::EvaluateGameweek, type: :service do
  def create_competition_pair(season:, gameweek:, winning_team:, losing_team:, draw: false)
    match = Match.create!(
      gameweek: gameweek,
      home_team: winning_team,
      away_team: losing_team,
      kickoff_at: 1.hour.ago,
      home_score: draw ? 1 : 2,
      away_score: 1,
      result_status: :finalized
    )

    user_a = User.create!(name: "Alice", email: "alice-#{SecureRandom.hex(4)}@example.com")
    user_b = User.create!(name: "Bob", email: "bob-#{SecureRandom.hex(4)}@example.com")

    entry_a = Entry.create!(user: user_a, season: season, status: :active)
    entry_b = Entry.create!(user: user_b, season: season, status: :active)

    [ match, entry_a, entry_b ]
  end

  it "progresses winning selections and marks the last active entry as winner" do
    season = Season.create!(name: "24/25", status: :active)
    gameweek = Gameweek.create!(season: season, number: 1, starts_at: 2.hours.ago)
    team_win = Team.create!(name: "Arsenal", short_name: "ARS", code: "ARS")
    team_lose = Team.create!(name: "Chelsea", short_name: "CHE", code: "CHE")

    match, winner_entry, loser_entry = create_competition_pair(
      season: season,
      gameweek: gameweek,
      winning_team: team_win,
      losing_team: team_lose
    )

    Selection.create!(entry: winner_entry, gameweek: gameweek, team: team_win, match: match)
    Selection.create!(entry: loser_entry, gameweek: gameweek, team: team_lose, match: match)

    described_class.new(gameweek: gameweek).call

    expect(winner_entry.reload).to be_status_winner
    expect(loser_entry.reload).to be_status_eliminated
    expect(season.reload).to be_status_finished
    expect(gameweek.reload).to be_evaluation_state_evaluated
    expect(winner_entry.selections.first).to be_outcome_progressed
    expect(loser_entry.selections.first).to be_outcome_eliminated
  end

  it "eliminates entries on draws" do
    season = Season.create!(name: "25/26", status: :active)
    gameweek = Gameweek.create!(season: season, number: 1, starts_at: 2.hours.ago)
    team_a = Team.create!(name: "Liverpool", short_name: "LIV", code: "LIV")
    team_b = Team.create!(name: "Everton", short_name: "EVE", code: "EVE")

    match, entry_a, entry_b = create_competition_pair(
      season: season,
      gameweek: gameweek,
      winning_team: team_a,
      losing_team: team_b,
      draw: true
    )

    Selection.create!(entry: entry_a, gameweek: gameweek, team: team_a, match: match)
    Selection.create!(entry: entry_b, gameweek: gameweek, team: team_b, match: match)

    described_class.new(gameweek: gameweek).call

    expect(entry_a.reload).to be_status_eliminated
    expect(entry_b.reload).to be_status_eliminated
    expect(entry_a.eliminated_reason).to eq("draw")
    expect(entry_b.eliminated_reason).to eq("draw")
  end

  it "marks season as wiped_out when all active entries are eliminated" do
    season = Season.create!(name: "26/27", status: :active)
    gameweek = Gameweek.create!(season: season, number: 1, starts_at: 2.hours.ago)
    team_win = Team.create!(name: "Brentford", short_name: "BRE", code: "BRE")
    team_lose = Team.create!(name: "West Ham", short_name: "WHU", code: "WHU")

    match, entry_a, entry_b = create_competition_pair(
      season: season,
      gameweek: gameweek,
      winning_team: team_win,
      losing_team: team_lose
    )

    Selection.create!(entry: entry_a, gameweek: gameweek, team: team_lose, match: match)
    Selection.create!(entry: entry_b, gameweek: gameweek, team: team_lose, match: match)

    described_class.new(gameweek: gameweek).call

    expect(season.reload).to be_status_wiped_out
    expect(season.winner_entry_id).to be_nil
    expect(entry_a.reload).to be_status_eliminated
    expect(entry_b.reload).to be_status_eliminated
  end

  it "is idempotent when evaluating an already evaluated gameweek" do
    season = Season.create!(name: "27/28", status: :active)
    gameweek = Gameweek.create!(season: season, number: 1, starts_at: 2.hours.ago, evaluation_state: :evaluated)

    result = described_class.new(gameweek: gameweek).call

    expect(result[:state]).to eq(:already_evaluated)
    expect(gameweek.reload).to be_evaluation_state_evaluated
  end

  it "raises when matches are not finalized" do
    season = Season.create!(name: "28/29", status: :active)
    gameweek = Gameweek.create!(season: season, number: 1, starts_at: 2.hours.ago)
    home = Team.create!(name: "Team A", short_name: "TA", code: "TAA")
    away = Team.create!(name: "Team B", short_name: "TB", code: "TBB")

    Match.create!(
      gameweek: gameweek,
      home_team: home,
      away_team: away,
      kickoff_at: 1.hour.ago,
      result_status: :pending
    )

    expect do
      described_class.new(gameweek: gameweek).call
    end.to raise_error(Competitions::EvaluateGameweek::IncompleteResultsError)
  end
end
