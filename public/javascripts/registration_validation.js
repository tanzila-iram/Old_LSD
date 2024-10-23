document.addEventListener("DOMContentLoaded", function() {
  var emailField = document.getElementById("login");
  var confirmEmailField = document.getElementById("login_confirm");
  var confirmEmailError = document.getElementById("login_confirm_error");

  var passwordField = document.getElementById("password1");
  var confirmPasswordField = document.getElementById("password_confirm");
  var confirmPasswordError = document.getElementById("password_confirm_error");

  function validateConfirmEmailField() {
    var emailValue = emailField.value.trim();
    var confirmEmailValue = confirmEmailField.value.trim();
    if (emailValue !== confirmEmailValue) {
      confirmEmailError.textContent = "Email addresses do not match.";
      confirmEmailError.style.display = "block";
    } else {
      confirmEmailError.style.display = "none";
    }
  }

  function validateConfirmPasswordField() {
    var passwordValue = passwordField.value.trim();
    var confirmPasswordValue = confirmPasswordField.value.trim();
    if (passwordValue !== confirmPasswordValue) {
      confirmPasswordError.textContent = "Passwords do not match.";
      confirmPasswordError.style.display = "block";
    } else {
      confirmPasswordError.style.display = "none";
    }
  }

  passwordField.addEventListener("input", validateConfirmPasswordField);
  emailField.addEventListener("input", validateConfirmEmailField);
  confirmEmailField.addEventListener("input", validateConfirmEmailField);
  confirmPasswordField.addEventListener("input", validateConfirmPasswordField);

  var submitButton = document.getElementById("lsd_user_submit");

  submitButton.disabled = true;
  submitButton.style.backgroundColor = "#cccccc";
  submitButton.style.color = "#666666";
  submitButton.style.cursor = "not-allowed";

  function validateForm() {
    var emailMatch = emailField.value === confirmEmailField.value;
    var passwordMatch = passwordField.value === confirmPasswordField.value;

    if (emailMatch && passwordMatch) {
      submitButton.disabled = false;
      submitButton.style.backgroundColor = "#4CAF50";
      submitButton.style.color = "#ffffff";
      submitButton.style.cursor = "pointer";
    } else {
      submitButton.disabled = true;
      submitButton.style.backgroundColor = "#cccccc";
      submitButton.style.color = "#666666";
      submitButton.style.cursor = "not-allowed";
    }
  }

  emailField.onkeyup = validateForm;
  confirmEmailField.onkeyup = validateForm;
  passwordField.onkeyup = validateForm;
  confirmPasswordField.onkeyup = validateForm;
});
