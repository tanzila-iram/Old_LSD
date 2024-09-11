$('#signout').click( function () {
	 	$(this).attr('disabled', 'disabled');
		$('#delete_lsd_session').trigger('submit');

                FB.Connect.logout(); return false;
	});