import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form", "match", "team", "submit", "lockWarning", "modal", "summary"]

  connect() {
    this.fixtureChanged()
  }

  fixtureChanged() {
    const selected = this.matchTarget.selectedOptions[0]
    const matchId = selected?.value || ""
    const locked = selected?.dataset?.locked === "true"

    this.toggleTeams(matchId)
    this.toggleLockState(locked)
  }

  confirm(event) {
    event.preventDefault()
    if (this.submitTarget.disabled) return

    const fixture = this.matchTarget.selectedOptions[0]?.textContent?.trim() || "Unknown fixture"
    const team = this.teamTarget.selectedOptions[0]?.textContent?.trim() || "Unknown team"
    this.summaryTarget.textContent = `Confirm ${team} for ${fixture}?`

    if (this.modalTarget.showModal) {
      this.modalTarget.showModal()
    }
  }

  cancel() {
    this.modalTarget.close()
  }

  submit() {
    this.submitTarget.disabled = true
    this.submitTarget.textContent = "Submitting..."
    this.modalTarget.close()
    this.formTarget.requestSubmit()
  }

  toggleTeams(matchId) {
    const used = new Set((this.teamTarget.dataset.usedTeamIds || "").split(",").filter(Boolean))

    Array.from(this.teamTarget.options).forEach((option) => {
      if (!option.dataset.matchId) return

      const sameMatch = option.dataset.matchId === matchId
      const teamUsed = used.has(option.value)

      option.hidden = !sameMatch
      option.disabled = !sameMatch || teamUsed
    })

    this.teamTarget.value = ""
  }

  toggleLockState(locked) {
    this.submitTarget.disabled = locked
    this.lockWarningTarget.classList.toggle("hidden", !locked)
  }
}
