import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "emptyState", "details", "time", "date", "patient", "doctor",
    "showButton", "anamnesisButton", "editButton", "deleteButton",
    "showModalDate", "showModalTime", "showModalPatient", "showModalDoctor", "showModalAnamnesis", "showModalAnamnesisList",
    "editForm", "editDateLabel", "editDoctorSelect", "editTimeSelect", "editSlotInput", "editSubmitButton", "editHelperText",
    "deleteForm", "deleteSummary"
  ]

  static values = {
    slots: Array
  }

  connect() {
    this.selectedElement = null
    this.currentAppointment = null
  }

  select(event) {
    const element = event.currentTarget
    const canManage = element.dataset.appointmentCanManage === "true"

    this.currentAppointment = {
      id: element.dataset.appointmentId,
      date: element.dataset.appointmentDate,
      dateIso: element.dataset.appointmentDateIso,
      time: element.dataset.appointmentTime,
      patient: element.dataset.appointmentPatient,
      doctor: element.dataset.appointmentDoctor,
      showUrl: element.dataset.appointmentShowUrl,
      editUrl: element.dataset.appointmentEditUrl,
      deleteUrl: element.dataset.appointmentDeleteUrl,
      canManage,
      slotId: element.dataset.appointmentSlotId,
      slotDoctorId: element.dataset.appointmentSlotDoctorId,
      slotDoctorEmail: element.dataset.appointmentSlotDoctorEmail,
      slotDate: element.dataset.appointmentSlotDate,
      slotDateLabel: element.dataset.appointmentSlotDateLabel,
      slotTime: element.dataset.appointmentSlotTime,
      anamnesisAnswers: JSON.parse(element.dataset.appointmentAnamnesis || "{}")
    }

    this.timeTarget.textContent = this.currentAppointment.time
    this.dateTarget.textContent = this.currentAppointment.date
    this.patientTarget.textContent = this.currentAppointment.patient
    this.doctorTarget.textContent = this.currentAppointment.doctor

    const hasAnamnesis = Object.entries(this.currentAppointment.anamnesisAnswers || {}).some(([, answer]) => String(answer).trim() !== "")

    this.showButtonTarget.classList.remove("d-none")
    this.anamnesisButtonTarget.classList.toggle("d-none", !(canManage && hasAnamnesis))
    this.editButtonTarget.classList.toggle("d-none", !canManage)
    this.deleteButtonTarget.classList.toggle("d-none", !canManage)

    this.emptyStateTarget.classList.add("d-none")
    this.detailsTarget.classList.remove("d-none")

    if (this.selectedElement) {
      this.selectedElement.classList.remove("appointments-calendar__event-button--selected")
    }

    element.classList.add("appointments-calendar__event-button--selected")
    this.selectedElement = element
  }

  openShowModal(event) {
    event.preventDefault()
    if (!this.currentAppointment) return

    this.showModalDateTarget.textContent = this.currentAppointment.date
    this.showModalTimeTarget.textContent = this.currentAppointment.time
    this.showModalPatientTarget.textContent = this.currentAppointment.patient
    this.showModalDoctorTarget.textContent = this.currentAppointment.doctor
    this.renderAnamnesis()
    this.openBootstrapModal("appointmentShowModal")
  }

  openAnamnesisModal(event) {
    event.preventDefault()
    if (!this.currentAppointment) return

    this.showModalDateTarget.textContent = this.currentAppointment.date
    this.showModalTimeTarget.textContent = this.currentAppointment.time
    this.showModalPatientTarget.textContent = this.currentAppointment.patient
    this.showModalDoctorTarget.textContent = this.currentAppointment.doctor
    this.renderAnamnesis()
    this.openBootstrapModal("appointmentShowModal")
  }

  openEditModal(event) {
    event.preventDefault()
    if (!this.currentAppointment || !this.currentAppointment.canManage) return

    this.editFormTarget.action = this.currentAppointment.editUrl.replace("/edit", "")
    this.editDateLabelTarget.textContent = this.currentAppointment.slotDateLabel
    this.populateDoctors(this.currentAppointment.slotDoctorId)
    this.populateTimes(this.currentAppointment.slotDoctorId, this.currentAppointment.slotId)
    this.editSlotInputTarget.value = this.currentAppointment.slotId
    this.editSubmitButtonTarget.disabled = false
    this.editHelperTextTarget.textContent = "Altere o médico ou horário e salve a consulta."
    this.openBootstrapModal("appointmentEditModal")
  }

  openDeleteModal(event) {
    event.preventDefault()
    if (!this.currentAppointment || !this.currentAppointment.canManage) return

    this.deleteFormTarget.action = this.currentAppointment.deleteUrl
    this.deleteSummaryTarget.textContent = `${this.currentAppointment.date} às ${this.currentAppointment.time}`
    this.openBootstrapModal("appointmentDeleteModal")
  }

  doctorChanged() {
    this.populateTimes(this.editDoctorSelectTarget.value)
  }

  timeChanged() {
    this.editSlotInputTarget.value = this.editTimeSelectTarget.value
    this.editSubmitButtonTarget.disabled = !this.editSlotInputTarget.value
  }

  populateDoctors(selectedDoctorId = "") {
    const doctors = this.uniqueDoctorsForDate()

    this.editDoctorSelectTarget.innerHTML = '<option value="">Selecione um médico</option>'
    doctors.forEach((doctor) => {
      const option = document.createElement("option")
      option.value = doctor.id
      option.textContent = doctor.email
      option.selected = String(selectedDoctorId) === String(doctor.id)
      this.editDoctorSelectTarget.appendChild(option)
    })

    this.editDoctorSelectTarget.disabled = doctors.length === 0
  }

  populateTimes(selectedDoctorId = "", selectedSlotId = "") {
    const doctorId = selectedDoctorId || this.editDoctorSelectTarget.value
    const slots = this.slotsForCurrentAppointment(doctorId)

    this.editTimeSelectTarget.innerHTML = '<option value="">Selecione um horário</option>'
    slots.forEach((slot) => {
      const option = document.createElement("option")
      option.value = slot.id
      option.textContent = slot.time
      option.selected = String(selectedSlotId) === String(slot.id)
      this.editTimeSelectTarget.appendChild(option)
    })

    this.editTimeSelectTarget.disabled = slots.length === 0
    if (!selectedSlotId) {
      this.editSlotInputTarget.value = ""
      this.editSubmitButtonTarget.disabled = true
    }
    this.editHelperTextTarget.textContent = slots.length === 0 ? "Nenhum horário livre para este médico neste dia." : "Selecione o horário e salve a alteração."
  }

  uniqueDoctorsForDate() {
    if (!this.currentAppointment) return []

    const selectedDate = this.currentAppointment.slotDate
    const doctors = this.availableSlotsForDate(selectedDate)
      .map((slot) => ({ id: String(slot.doctor_id), email: slot.doctor_email }))

    doctors.push({ id: String(this.currentAppointment.slotDoctorId), email: this.currentAppointment.slotDoctorEmail })

    return doctors.filter((doctor, index, collection) => collection.findIndex((item) => item.id === doctor.id) === index)
  }

  slotsForCurrentAppointment(doctorId) {
    if (!this.currentAppointment || !doctorId) return []

    const selectedDate = this.currentAppointment.slotDate
    const slots = this.availableSlotsForDate(selectedDate)
      .filter((slot) => String(slot.doctor_id) === String(doctorId))

    if (String(this.currentAppointment.slotDoctorId) === String(doctorId)) {
      slots.push({
        id: this.currentAppointment.slotId,
        doctor_id: this.currentAppointment.slotDoctorId,
        doctor_email: this.currentAppointment.slotDoctorEmail,
        date: this.currentAppointment.slotDate,
        date_label: this.currentAppointment.slotDateLabel,
        time: this.currentAppointment.slotTime
      })
    }

    return slots.filter((slot, index, collection) => collection.findIndex((item) => String(item.id) === String(slot.id)) === index)
      .sort((a, b) => a.time.localeCompare(b.time))
  }

  availableSlotsForDate(date) {
    return this.slotsValue.filter((slot) => slot.date === date)
  }

  openBootstrapModal(id) {
    const modalElement = document.getElementById(id)
    if (!modalElement || !window.bootstrap) return

    window.bootstrap.Modal.getOrCreateInstance(modalElement).show()
  }

  renderAnamnesis() {
    const answers = Object.entries(this.currentAppointment.anamnesisAnswers || {}).filter(([, answer]) => String(answer).trim() !== "")
    this.showModalAnamnesisListTarget.innerHTML = ""

    if (answers.length === 0) {
      this.showModalAnamnesisTarget.classList.add("d-none")
      return
    }

    this.showModalAnamnesisTarget.classList.remove("d-none")
    answers.forEach(([question, answer]) => {
      const card = document.createElement("div")
      card.className = "card border-0 bg-light"
      card.innerHTML = `<div class="card-body p-3"><div class="fw-semibold mb-1">${question}</div><div class="small text-muted">${answer}</div></div>`
      this.showModalAnamnesisListTarget.appendChild(card)
    })
  }
}
