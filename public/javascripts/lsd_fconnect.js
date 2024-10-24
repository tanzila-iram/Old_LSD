if (typeof FB !== 'undefined') {
	$('#signout').click( function () {
		$(this).attr('disabled', 'disabled');
		$('#delete_lsd_session').trigger('submit');

		FB.Connect.logout(); return false;
	});
	console.log('FB SDK initialized for LSD App.');
} else {
	console.log('FB SDK not loaded.');
}