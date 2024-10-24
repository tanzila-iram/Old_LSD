/** JS auxiliar functions for LSD
 * author: lufeceba@inqbation.com
 * copyright: inQbation.com 2008
 **/
var lval = {'username':'user', 'password':'password', 'searchinput':'search'};
var flashfinished = true;
var popupopen = false;
var preload = new Array();
var path2img = "/images/";
var gidx = 0;
var pass = 1;
var animate_qtimeout = 10000;
var loginbox_status = false;

//$(document).ready( function() {
    /* jucachap, facebook connect */
    //$("head").append('<script type="text/javascript" src="http://static.ak.connect.facebook.com/js/api_lib/v0.4/FeatureLoader.js.php/en_US"></script>'+'<script type="text/javascript">FB.init("f21bfa84ca4cb29f57e8c7fb2ac3bae2");</script>');
    /* end facebook connect */
//});

/** added by lufeceba to override browser detection by jQuery - buggy on IE8 **/
(function($) {
    var userAgent = navigator.userAgent.toLowerCase();

    $.browser = {
        version: (userAgent.match( /.+(?:rv|it|ra|ie)[\/: ]([\d.]+)/ ) || [0,'0'])[1],
        safari: /webkit/.test( userAgent ),
        opera: /opera/.test( userAgent ),
        msie: /msie/.test( userAgent ) && !/opera/.test( userAgent ),
        mozilla: /mozilla/.test( userAgent ) && !/(compatible|webkit)/.test( userAgent )
    };

	if($.browser.msie) {
        $.browser.version = userAgent.match( /.+:rv|it|ra|ie[\/: ]([\d.]+)/ )[1];
    }

})(jQuery);

function animate_text(msg, i, msg2) {
	if( !popupopen || i == 1 ) {
		$('.animation_message').hide().html(msg).fadeIn('slow');
		switch(i) {
			case 2: setTimeout('animate_stage2()', 3000); break;
			case 1:
				setTimeout("animate_text(\"<div class='divhidden'><img src='/images/'+lang+'_decision_btn_normal.jpg' alt='button' />"+msg2+"</div>\", 2,\""+msg2+"\" )", 3000);
//				animate_questions(0);
				break;
		}
	} else
		setTimeout("animate_text(\""+ msg +"\", "+ i +", \""+ msg2 +"\")", 500);
}
function animate_stage2() {
	$('.animation_message').hide();
	$('.animation_stage2').fadeIn('slow');
	$('#img_label_sm').css('left', parseInt($('#hpi_1').offset().left)+10);
//	animate_questions(0);
}

function animate_questions(idx) {
	if( !popupopen || idx == 0) {
		if (questions[idx] != '') {
			if (questions[idx].length >= 55)
				divpt = "12px";
			else
				divpt = "23px";

			if (pass == 1) {
				$('#text_decision').hide().html('<div style="background-color:#fff;">' + questions[idx] + '</div>').css('padding-top', divpt);
				$('#text_decision_simon').hide().html(texts[idx]);
				if(idx == 5)
					$('#text_decision_simon').css({'height': '113px', 'padding-top': '5px'});
				$('#text_decision, #text_decision_simon').fadeIn('slow');
			}
		}
		if( flashfinished == true ) {
			$('#home_video').html("<img src='" + path2img + aimages[idx] + "' alt='image' />");
		}
		gidx = idx;
		idx++;

		if (idx == questions.length) {
			pass++;
			if (pass > 1) {
				idx = questions.length - 3;
				animate_qtimeout = 4000;
			} else
				idx = 0;
		}
	}
	setTimeout("animate_questions("+idx+")", animate_qtimeout);
}
function playhomevideo(msgplay, msgstop){
	flashfinished = false;
	$('#video').flashembed({src: 'video/video.swf', wmode: 'transparent'});
	$('#playvideo').hide();
	$('#stopvideo').fadeIn('slow');
}
function stophomevideo(msgplay, msgstop) {
	flashfinished = true;
	$('#video').html("<img src='" + path2img + aimages[gidx] + "' alt='image' />");
	$('#stopvideo').hide();
	$('#playvideo').fadeIn('slow');
}
function videofinishes() {
	flashfinished = true;
	$('#video_closebtn').html('CLOSE');
	$('#stopvideo').hide();
	$('#playvideo').fadeIn('slow');
}

function preload_images() {
	for( i=0; i < aimages.length; i++ ) {
		preload[i] = document.createElement('img');
		preload[i].setAttribute('src', path2img + aimages[i]);
	}
}
// allows multiple messajes displayed by simon bubble
function animate_simonbubble(idx, time) {
	$('#simon_tooltip').html('<div>'+ simonbubble[idx] +'</div>').slideDown(); //'slow'	
	idx++;
 	if (idx == simonbubble.length+1) {
		idx = 0;
		$('#simon_tooltip').hide();
	}
	else {
		setTimeout("animate_simonbubble(" + idx + "," + time + ")", time);
	}	
}

function summary_simonbubble(percentaje, selectedtools) {
	//position_bubble();
	if (percentaje >= 0 && percentaje < 1)
		if (selectedtools == "chk_selectedtools_myscores,chk_selectedtools_mylifematch,chk_selectedtools_mypointsofview")
			$('#simon_tooltip').html('<div>' + simonbubble[1] + '</div>').slideDown('slow');
		else {
			$('#simon_tooltip').html('<div>' + simonbubble[0] + '</div>').slideDown('slow');
			$('#tietextfor_alltools').show();
		}
	else
		if (percentaje >= 1 && percentaje <= 10)
			$('#simon_tooltip').html('<div>' + simonbubble[2] + '</div>').slideDown('slow');
		else
			if (percentaje > 10 && percentaje <= 30)
				$('#simon_tooltip').html('<div>' + simonbubble[3] + '</div>').slideDown('slow');
			else
				$('#simon_tooltip').html('<div>' + simonbubble[4] + '</div>').slideDown('slow');
	
}

function toggle_simon_tooltip() {
	if($("#simon_tooltip").is(':visible'))
		$("#simon_tooltip").fadeOut('slow');
	else
        $("#simon_tooltip").fadeIn('slow');
}

function validate_frm_login() {
	golgn = true;
	if ($('#username').val() == '') {
		$('#username').addClass('fld_alert');
		golgn = false;
	}
	if ($('#password').val() == '') {
		$('#password').addClass('fld_alert');
		golgn = false;
	}
	return golgn;
}

function position_bubble() {
	icoleft = 20;
	icopos = $('#simon_icon').offset();
	icoleft = parseInt(icopos['left']) - parseInt($('#simon_tooltip').width()) - icoleft;
	$('#simon_tooltip').css({left: icoleft + 'px', top: '8px'}).hide();
}
function toggle_loginbox(cookie) {
	if (loginbox_status)
		close_loginbox();
	else {
		$("#loginbox").fadeIn('slow');
		loginbox_status = !loginbox_status;
		if (cookie == 1)
			$('#password').focus();
	}
}
function close_loginbox() {
	$("#loginbox").fadeOut('slow');
	loginbox_status = !loginbox_status;
}

$(document).ready( function() {

	if( !$.browser.msie ) {
		$('#password').each( function() {
			this.type = 'text';
		});
	}
	$('.labeled').bind('focus', function() {
		pos = $(this).attr('id');
		if( !$.browser.msie && pos == 'password') this.type='password';
		if( this.value == lval[pos] ) this.value = '';
	}).bind('blur', function() {
		pos = $(this).attr('id');
		if( this.value == '' ) {
			this.value = lval[pos];
			if(!$.browser.msie &&  pos == 'password') this.type='text';
		}
	}).attr('autocomplete','off');

	$('#decision_btn').bind('mousedown', function() {
		$(this).attr('src','/images/'+lang+'/decision_btn_pressed.jpg');
	}).bind('mouseup', function() {
		$(this).attr('src','/images/'+lang+'/decision_btn_normal.jpg');
	}).bind('mouseout', function() {
		$(this).attr('src','/images/'+lang+'/decision_btn_normal.jpg');
	});

	$('.button_sigin_search').click(function() {
		return validate_frm_login();
	});

	// fixing bubble position on IE
	if( $.browser.msie ) {
		if(parseInt($.browser.version) < 7 ) {
			$('#content_internal').css('visibility', 'hidden');
			$('#sidebar').hide('fast');
			$('#browserError').jqm({modal: true});
			$('#browserError').jqmShow();
		}
		$('#simon_tooltip').css('left', $('body').offset().left);
		$('#loginbox').css('left', $('body').offset().left);
		$(window).bind('resize', function() {
			$('#simon_tooltip').css('left', $('body').offset().left);
			$('#loginbox').css('left', $('body').offset().left);
		});
	}
	if($('#simon_icon').attr('title') != "") {
		//$('#simon_tooltip').html('<div>'+ $('#simon_icon').attr('title') +'<\/div>').slideDown('slow');
	}

        /* old logout */
        $('#signout').click( function () {
            $(this).attr('disabled', 'disabled');
            $('#delete_lsd_session').trigger('submit');
		});
        /* logout with facebook connect */
		if (typeof FB !== 'undefined') {
			$('#signout').click( function () {
				$(this).attr('disabled', 'disabled');
				FB.Connect.logout(function () {
					window.location = "/lsd_sessions/destroy";
				});
				return false;
			});
			console.log('FB SDK initialized for LSD App.');
		} else {
			console.log('FB SDK not loaded.');
		}

	/*************************************************************************************/
	//send generic email --footer icon	
	var gmailclosed = true;
        var gemail_top = 1;
	$('#generic_email').jqDrag('.jqDrag').jqm({ 
		overlay: 0,
		onShow: function(h) {
			/* callback executed when a trigger click. Show notice */
                        if(gemail_top==1)
                            hbpos = $('#icon_gemail_top').offset();
                        else
                            hbpos = $('#icon_gemail').offset();
                        //alert('left' + hbpos.left + ', top: ' + hbpos.top);
                        if(hbpos.top > 1000){ //icono en la barra inferior
                            $('#generic_email').css({left: parseInt(hbpos.left)-250 +'px', top: parseInt(hbpos.top)-58 +'px', width: '250px' });
                        }
                        else{
                            $('#generic_email').css({left: parseInt(hbpos.left)-250 +'px', top: parseInt(hbpos.top) +'px', width: '250px' });
                        }
                        h.w.slideDown();
                        gmailclosed = !gmailclosed;
		},
		onHide: function(h) {
			/* callback executed on window hide. Hide notice, overlay. */
			h.w.slideUp("slow",function() { if(h.o) h.o.remove(); }); 
			gmailclosed = !gmailclosed;
		} 
	});
        $('#icon_gemail_top').click(function() {
                gemail_top = 1;
		if(gmailclosed) {
			$('#generic_email').jqmShow();
		} else {
			$('#generic_email').jqmHide();
		}
		return false;
	});
        $('#icon_gemail').click(function() {
                gemail_top = 0;
		if(gmailclosed) {
			$('#generic_email').jqmShow();
		} else {
			$('#generic_email').jqmHide();
		}
		return false;
	});
	$('#alert_gemail').jqm({
		overlay: 70,
		modal: true,
		onShow: function(h) { h.w.fadeIn('normal'); },
		onHide: function(h) { h.w.fadeOut("slow",function() { if(h.o) h.o.remove(); }); }
	});
});

/* review words in a form in order to restrict inputs */
function validatewords(inputarray){
	var restrictedwords = ["suicide", "kill", "slaughter", "murder", "drugs", "homicide", "rape", "violate", "molest", "alcohol", "arrest", "attack", "abuse", "crime", "beat", "slap", "drunk", "illegal", "violence", "jail", "steal", "rob", "burglary", "robbery", "theft", "vandalize"];
	var	flag = true
	$.each(inputarray, function() {
      if ($.inArray($.trim(this).toLowerCase(), restrictedwords) >= 0)
      	flag = false;
    });

	return flag;
}

function playpopupvideo(msgplay, msgstop){
	$('#popup_video').flashembed({src: 'video/video.swf', wmode: 'transparent'});
}

function lsd_swap_image(thenewimg, obj) {
	$(obj).attr('src', 'images/'+thenewimg);
}

//send generic email --footer icon
function sendgEmail(urlemailer, onerecipient, validemail, emailok){
	$('#alert_gemail').append($("<div style='text-align: center'><input type='button' value='OK' class='jqmClose' /></div>"));
	$('#btn_gemail').attr('disabled',true);
	$('#new_lsd_generic_email textarea').html($.trim($('#new_lsd_generic_email textarea').html()));
	
	epat = /^[a-z][a-z0-9\.\_\-]*@[a-z][a-z0-9\-\_]*(\.[a-z]+)+$/i
	$('#new_lsd_generic_email :text').each(function() {
		this.value = $.trim(this.value);
	});
	if ($('#gemail_to').val() != "") {
		$('#new_lsd_generic_email textarea').html($.trim($('#new_lsd_generic_email textarea').html()));
		em2ch = $('#new_lsd_generic_email .emailto').val().split(/\,\s*/);
		for (i = 0; i < em2ch.length; i++) {
			em2ch[i] = $.trim(em2ch[i]);
			if (em2ch[i] != "") {
				if (!epat.test(em2ch[i])) {
					alert(validemail);
					$('#btn_gemail').removeAttr('disabled');
					return false;
				}
			}
		}
		$.get(urlemailer, { 
		 authenticity_token: $("input[name='authenticity_token']").val(),
		 emailto: $('#gemail_to').val(), message: $('#gemail_msg').val()
		},
		 function (data){
			 if(data=="1"){
				 $('#alert_gemail p').eq(0).html(emailok);
				 $('#generic_email').jqmHide();
			 }	
			 else{
				 $('#alert_gemail p').eq(0).html(emailok);
			 }
			 $('#alert_gemail').jqmShow();
			 $('#btn_gemail').removeAttr('disabled');
		 } //end function			 
		); //end get		 
	}
	else{
		alert(onerecipient);
		$('#btn_gemail').removeAttr('disabled');
		return false;
	}				
}

function sendgEmail2(urlemailer, onerecipient, validemail, emailok, fillfileds) {
	//$('#alert_gemail').append($("<div style='text-align: center'><input type='button' value='OK' class='jqmClose' /></div>"));
	$('#btn_gemail').attr('disabled',true);
	$('#new_lsd_generic_email textarea').html($.trim($('#new_lsd_generic_email textarea').html()));

	epat = /^[a-z][a-z0-9\.\_\-]*@[a-z][a-z0-9\-\_]*(\.[a-z]+)+$/i
	$('#new_lsd_generic_email :text').each(function() {
		this.value = $.trim(this.value);
	});
	if ($('#gemail_to').val() != "") {
            if($('#gemail_name').val() != "" && $('#gemail_from').val() != "" && epat.test($('#gemail_from').val())) {
		$('#new_lsd_generic_email textarea').html($.trim($('#new_lsd_generic_email textarea').html()));
		em2ch = $('#new_lsd_generic_email .emailto').val().split(/\,\s*/);
		for (i = 0; i < em2ch.length; i++) {
			em2ch[i] = $.trim(em2ch[i]);
			if (em2ch[i] != "") {
				if (!epat.test(em2ch[i])) {
					alert(validemail);
					$('#btn_gemail').removeAttr('disabled');
					return false;
				}
			}
		}
		$.get(urlemailer, {
		 authenticity_token: $("input[name='authenticity_token']").val(),
		 emailto: $('#gemail_to').val(), message: $('#gemail_msg').val(),
                 gemailname: $('#gemail_name').val(), gemailfrom: $('#gemail_from').val()
		},
		 function (data){
                         $('#alert_gemail').append($("<div style='text-align: center'><input type='button' value='OK' class='jqmClose' /></div>"));
			 if(data=="1"){
				 $('#alert_gemail p').eq(0).html(emailok);
				 $('#generic_email').jqmHide();
			 }
			 else{
				 $('#alert_gemail p').eq(0).html(emailok);
			 }
			 $('#alert_gemail').jqmShow();
			 $('#btn_gemail').removeAttr('disabled');
		 } //end function
		); //end get
            }else{
                    alert(fillfileds);
                    $('#btn_gemail').removeAttr('disabled');
                    return false;
            }
	}
	else{
		alert(onerecipient);
		$('#btn_gemail').removeAttr('disabled');
		return false;
	}
        return false;
}

function fbs_click() {
    u=location.href;
    t=document.title;
    window.open('http://www.facebook.com/sharer.php?u='+encodeURIComponent(u)+'&t='+encodeURIComponent(t),'sharer','toolbar=0,status=0,width=626,height=436');
    return false;
}
