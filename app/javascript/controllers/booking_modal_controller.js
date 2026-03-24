import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["dateLabel", "doctorSelect", "timeSelect", "slotInput", "submitButton", "helperText", "anamnesisSection", "anamnesisTitle", "anamnesisFields"]
  static values = {
    slots: Array,
    templates: Object,
    openDate: String,
    selectedSlotId: Number
  }

  connect() {
    if (this.hasSelectedSlotIdValue) {
      this.loadExistingSelection()
    } else if (this.hasOpenDateValue) {
      this.openModalForDate(this.openDateValue)
    }
  }

  openForDate(event) {
    event.preventDefault()
    this.openModalForDate(event.currentTarget.dataset.date)
  }

  doctorChanged() {
    this.populateTimes()
  }

  timeChanged() {
    this.slotInputTarget.value = this.timeSelectTarget.value
    this.submitButtonTarget.disabled = !this.slotInputTarget.value
  }

  openModalForDate(date) {
    this.selectedDate = date
    this.slotInputTarget.value = ""
    this.submitButtonTarget.disabled = true
    this.renderDateLabel()
    this.clearAnamnesis()
    this.populateDoctors()
    this.showModal()
  }

  loadExistingSelection() {
    const selectedSlot = this.slotsValue.find((slot) => Number(slot.id) === this.selectedSlotIdValue)
    if (!selectedSlot) return

    this.selectedDate = selectedSlot.date
    this.renderDateLabel()
    this.populateDoctors(String(selectedSlot.doctor_id))
    this.populateTimes(String(selectedSlot.doctor_id), String(selectedSlot.id))
    this.slotInputTarget.value = String(selectedSlot.id)
    this.submitButtonTarget.disabled = false
    this.helperTextTarget.textContent = "Altere o médico ou horário e salve a consulta."
  }

  renderDateLabel() {
    const firstSlot = this.slotsValue.find((slot) => slot.date === this.selectedDate)
    this.dateLabelTarget.textContent = firstSlot ? firstSlot.date_label : this.selectedDate
  }

  populateDoctors(selectedDoctorId = "") {
    const doctors = this.uniqueDoctorsForDate()

    this.doctorSelectTarget.innerHTML = '<option value="">Selecione um médico</option>'
    doctors.forEach((doctor) => {
      const option = document.createElement("option")
      option.value = doctor.id
      option.textContent = doctor.email
      option.selected = String(selectedDoctorId) === String(doctor.id)
      this.doctorSelectTarget.appendChild(option)
    })

    this.doctorSelectTarget.disabled = doctors.length === 0
    this.populateTimes(selectedDoctorId)
    this.renderAnamnesisForDoctor(selectedDoctorId)
  }

  populateTimes(selectedDoctorId = "", selectedSlotId = "") {
    const doctorId = selectedDoctorId || this.doctorSelectTarget.value
    const slots = this.slotsForSelection(doctorId)

    this.timeSelectTarget.innerHTML = '<option value="">Selecione um horário</option>'
    slots.forEach((slot) => {
      const option = document.createElement("option")
      option.value = slot.id
      option.textContent = slot.time
      option.selected = String(selectedSlotId) === String(slot.id)
      this.timeSelectTarget.appendChild(option)
    })

    this.timeSelectTarget.disabled = slots.length === 0
    if (!selectedSlotId) {
      this.slotInputTarget.value = ""
      this.submitButtonTarget.disabled = true
    }
    this.helperTextTarget.textContent = slots.length === 0 ? "Nenhum horário livre para este médico neste dia." : "Selecione o horário e confirme a consulta."
    this.renderAnamnesisForDoctor(doctorId)
  }

  uniqueDoctorsForDate() {
    const doctors = this.slotsValue
      .filter((slot) => slot.date === this.selectedDate)
      .map((slot) => ({ id: String(slot.doctor_id), email: slot.doctor_email }))

    return doctors.filter((doctor, index, collection) => collection.findIndex((item) => item.id === doctor.id) === index)
  }

  slotsForSelection(doctorId) {
    if (!doctorId) return []

    return this.slotsValue.filter((slot) => slot.date === this.selectedDate && String(slot.doctor_id) === String(doctorId))
  }

  showModal() {
    const modalElement = document.getElementById("newAppointmentModal")
    if (!modalElement || !window.bootstrap) return

    window.bootstrap.Modal.getOrCreateInstance(modalElement).show()
  }

  renderAnamnesisForDoctor(doctorId) {
    const template = this.templatesValue[String(doctorId)] || this.templatesValue[doctorId]
    this.anamnesisFieldsTarget.innerHTML = ""

    if (!doctorId || !template || !template.questions || template.questions.length === 0) {
      this.clearAnamnesis()
      return
    }

    this.anamnesisSectionTarget.classList.remove("d-none")
    this.anamnesisTitleTarget.textContent = template.title

    template.questions.forEach((question) => {
      const wrapper = document.createElement("div")
      wrapper.className = "col-12"

      const label = document.createElement("label")
      label.className = "form-label"
      label.textContent = question

      const textarea = document.createElement("textarea")
      textarea.className = "form-control"
      textarea.name = `appointment[anamnesis_answers][${question}]`
      textarea.rows = 3
      textarea.required = true

      wrapper.appendChild(label)
      wrapper.appendChild(textarea)
      this.anamnesisFieldsTarget.appendChild(wrapper)
    })
  }

  clearAnamnesis() {
    this.anamnesisSectionTarget.classList.add("d-none")
    this.anamnesisTitleTarget.textContent = "Anamnese"
    this.anamnesisFieldsTarget.innerHTML = ""
  }
}
