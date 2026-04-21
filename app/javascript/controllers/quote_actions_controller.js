import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  copy(event) {
    const quote = event.currentTarget.dataset.quote
    if (!quote) return

    navigator.clipboard?.writeText(quote)
    event.currentTarget.textContent = "คัดลอกแล้ว"
  }

  share(event) {
    const quote = event.currentTarget.dataset.quote
    if (!quote) return

    if (navigator.share) {
      navigator.share({ text: quote })
      return
    }

    navigator.clipboard?.writeText(quote)
    event.currentTarget.textContent = "คัดลอกแล้ว"
  }
}
