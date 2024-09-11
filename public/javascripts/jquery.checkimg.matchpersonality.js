/* Copyright (c) 2007 Yves ASTIER (yves.astier@hotmail.fr)
 * Licensed under GPL (http://www.opensource.org/licenses/gpl-license.php)
 * Use only for non-commercial usage.
 * Usage autorisé uniquement dans un cadre non-commercial.
 *
 * Version : 1.2
 *
 * Requires: jQuery 1.2+
 */
/**
 * checkboxes with class: dominant and alternative must exist
 * hidden fields with ids: dominant and alternative must exist 
 * changes on click function for img bind!
 */
(function($)
{
	$.fn.CheckImg = function(img0, img1, path, domtxt, alttxt)
	{
		var I = function(etat) {
			return etat ? 1 : 0;
		};

		var GetChk = function(Obj)
		{
			return I(Obj.attr('checked'));
		};

		var AddAttr = function(Obj, Attr)
		{
			var a = Obj.prev().attr(Attr);
			Obj.attr(Attr, a == null ? '' : a);
		};

		if(!path) path = '';
		var ImgArray = [path + img0, path + img1];

		$(this)
			.attr('style', 'display:none;visibility:hidden;')
			.after('<img />')
			.next()
			.each(function()
				{
					$(this).attr('src', ImgArray[GetChk($(this).prev())]);
					AddAttr($(this), 'title');
					AddAttr($(this), 'alt');
				}
			)
			.bind('click', function()
				{
					$tch = $(this).prev();
					var a = I(!GetChk($tch));
					if(a) {
						if($tch.is('.chdominant')) {
							$('.chdominant').removeAttr('checked').next().attr('src',ImgArray[0]);
							$('#dominant').val($tch[0].value);
							if( $('#alternative').val() == $tch[0].value && $tch[0].value!=0) {
								$('#alt_'+$tch[0].value).removeAttr('checked').next().attr('src',ImgArray[0]);								
								$('#alternative').val('0');								
								$('#alt_0').next().attr('src',ImgArray[1]);
								$('#check_alternative').html("");
								//$('#check_alternative').html($('#alternativename_'+$tch[0].value).text()+' '+alttxt);
							}
							$('#check_dominant').html($('#alternativename_'+$tch[0].value).text()+' '+domtxt);
						} else if($tch.is('.chalternative')) {
							$('.chalternative').removeAttr('checked').next().attr('src',ImgArray[0]);
							$('#alternative').val($tch[0].value);
							if( $('#dominant').val() == $tch[0].value && $tch[0].value!=0) {
								$('#dom_'+$tch[0].value).removeAttr('checked').next().attr('src',ImgArray[0]);
								$('#dominant').val('0');								
								$('#dom_0').next().attr('src',ImgArray[1]);
								$('#check_dominant').html("");
								//$('#check_dominant').html($('#alternativename_'+$tch[0].value).text()+' '+domtxt);
							}
							$('#check_alternative').html($('#alternativename_'+$tch[0].value).text()+' '+alttxt);
						}
					} else {
						if ($tch.is('.chdominant')) { 
							$('#dominant').val('0'); 
							$('#check_dominant').html($('#alternativename_'+$tch[0].value).text()+' '+domtxt);
						} else {
							$('#alternative').val('0');
							$('#check_alternative').html($('#alternativename_'+$tch[0].value).text()+' '+alttxt);
						}
					}
					$(this).attr('src', ImgArray[a]);
					$tch[0].checked = Boolean(a);
					
				}
			);

		return this.each(function(){});
	}
})(jQuery);