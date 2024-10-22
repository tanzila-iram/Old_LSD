// Function to show the help modal
document.addEventListener("DOMContentLoaded", function() {
    const helpDialog = document.getElementById('helpdialog');
    const helpLink = document.getElementById('lnk_help');
    const closeButton = document.getElementById('helpCloseBtn');
    let hpclosed = true;

    // Function to show the modal
    function showHelpDialog() {
        const helpButtonPos = helpLink.getBoundingClientRect();  // Get position of the link
        helpDialog.style.display = 'block';  // Show dialog
        helpDialog.style.position = 'absolute';  // Position it manually
        helpDialog.style.left = (helpButtonPos.left - 205) + 'px';
        helpDialog.style.top = (helpButtonPos.top + 28) + 'px';
        helpDialog.style.width = '250px';
        hpclosed = false;
    }

    // Function to hide the modal
    function hideHelpDialog() {
        helpDialog.style.display = 'none';  // Hide dialog
        hpclosed = true;
    }

    // Event listener to open/close the modal
    helpLink.addEventListener('click', function(event) {
        event.preventDefault();  // Prevent default anchor behavior
        if (hpclosed) {
            showHelpDialog();  // Show the modal
        } else {
            hideHelpDialog();  // Hide the modal
        }
    });

    // Event listener to close the modal when clicking the close icon
    closeButton.addEventListener('click', function() {
        hideHelpDialog();  // Hide dialog when close button is clicked
    });
  });