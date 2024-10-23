/** JS auxiliar functions for LSD
 * author: lufeceba@inqbation.com
 * copyright: inQbation.com 2008
 **/
var lval = {'username':'user', 'password':'password', 'searchinput':'search'};
var flashfinished = false;
var preload = new Array();
var path2img = "video/";

function animate_text(msg, i) {
	jQuery('.animation_message').hide().html(msg).fadeIn('slow');
	switch(i) {
		case 2: setTimeout('animate_stage2()', 3000); break;
		case 1:
			setTimeout("animate_text(\"<div class='divhidden'><img src='/images/decision_btn_normal.jpg' alt='button' />Now there is help</div>\", 2)", 2000);
			setTimeout("jQuery('.animation_message img').css('visibility','visible').fadeIn()", 3000);
			break;
	}
}
function animate_stage2() {
	jQuery('.animation_message').hide();
	jQuery('.animation_stage2').fadeIn('slow');
	animate_questions(0)
}

function animate_questions(idx) {
	jQuery('#text_decision').hide().html('<div style="background-color:#fff;">'+questions[idx]+'</div>').fadeIn('slow');
	if( flashfinished == true && idx != questions.length-1 ) {
		jQuery('#home_video').html("<img src='" + path2img + aimages[idx] + "' alt='image' />");
	}
	idx++;
	if (idx==questions.length) idx=0;
	setTimeout("animate_questions("+idx+")", 3000);
}

function videofinishes() {
	flashfinished = true;
}

function preload_images() {
	for( i=0; i < aimages.length; i++ ) {
		preload[i] = document.createElement('img');
		preload[i].setAttribute('src', path2img + aimages[i]);
	}
}

jQuery(document).ready( function() {
	if( !jQuery.browser.msie ) {
		jQuery('#password').each( function() {
			this.type = 'text';
		});
	}
	jQuery('.labeled').bind('focus', function() {
		pos = jQuery(this).attr('id');
		if( !jQuery.browser.msie && pos == 'password') this.type='password';
		if( this.value == lval[pos] ) this.value = '';
	}).bind('blur', function() {
		pos = jQuery(this).attr('id');
		if( this.value == '' ) {
			this.value = lval[pos];
			if(!jQuery.browser.msie &&  pos == 'password') this.type='text';
		}
	});

	// fixing background image position
	var foopos = jQuery('#footer').offset();
	var foonewtop = parseInt(foopos['top']) + parseInt(jQuery('#footer').outerHeight()) - 602; // 602 is the height of the bg
	jQuery('body').css('background-position', '0px '+foonewtop+'px' );

});
