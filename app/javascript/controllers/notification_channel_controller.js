import { Controller } from "@hotwired/stimulus"
import { consumer } from "channels/consumer"

export default class extends Controller {
  static targets = ["notificationList", "notificationCount", "unreadBadge"]

  connect() {
    this.subscription = consumer.subscriptions.create(
      { channel: "NotificationChannel" },
      {
        received: (data) => this.handleReceived(data),
        connected: () => this.handleConnected(),
        disconnected: () => this.handleDisconnected()
      }
    )
  }

  disconnect() {
    if (this.subscription) {
      this.subscription.unsubscribe()
    }
  }

  handleReceived(data) {
    this.prependNotification(data)
    this.updateUnreadCount()
    this.showToast(data.message)
  }

  handleConnected() {
    console.log("Notification channel connected")
  }

  handleDisconnected() {
    console.log("Notification channel disconnected")
  }

  prependNotification(data) {
    if (!this.notificationListTarget) return

    const notification = this.createNotificationElement(data)
    this.notificationListTarget.prepend(notification)
  }

  createNotificationElement(data) {
    const template = document.createElement("div")
    template.className = "block hover:bg-gray-50 transition-colors bg-blue-50"
    template.dataset.notificationId = data.id
    template.innerHTML = `
      <div class="px-6 py-4 flex items-start gap-4">
        <div class="flex-shrink-0">
          <div class="w-10 h-10 rounded-full bg-blue-100 flex items-center justify-center">
            <i class="fas fa-bell text-blue-600 text-sm"></i>
          </div>
        </div>
        <div class="flex-1 min-w-0">
          <div class="flex items-start justify-between gap-4">
            <div class="flex-1">
              <p class="text-gray-900 font-semibold text-sm leading-relaxed">
                ${this.escapeHtml(data.message)}
              </p>
              <p class="text-gray-500 text-xs mt-1">
                Just now
              </p>
            </div>
            <div class="flex-shrink-0">
              <div class="w-2 h-2 bg-blue-600 rounded-full"></div>
            </div>
          </div>
        </div>
      </div>
    `
    return template
  }

  updateUnreadCount() {
    if (!this.unreadBadgeTarget) return

    const count = parseInt(this.unreadBadgeTarget.textContent || "0") + 1
    this.unreadBadgeTarget.textContent = count > 99 ? "99+" : count
    this.unreadBadgeTarget.classList.remove("hidden")
  }

  showToast(message) {
    const toastContainer = document.querySelector("[data-controller='toast']")
    if (!toastContainer) return

    const toast = document.createElement("div")
    toast.className = "p-4 rounded-md shadow-md text-white bg-blue-500"
    toast.dataset.controller = "toast"
    toast.dataset.toastTarget = "message"
    toast.dataset.action = "animationend->toast#remove"
    toast.style.animation = "fadeIn 0.3s ease-out"
    toast.innerHTML = this.escapeHtml(message)

    const existingToasts = document.querySelector(".fixed.top-4.right-4")
    if (existingToasts) {
      existingToasts.appendChild(toast)
    }
  }

  escapeHtml(text) {
    const div = document.createElement("div")
    div.textContent = text
    return div.innerHTML
  }
}