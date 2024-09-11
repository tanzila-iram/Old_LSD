/* Copyright (c) 2007 Yves ASTIER (yves.astier@hotmail.fr)
 * Licensed under GPL (http://www.opensource.org/licenses/gpl-license.php)
 * Use only for non-commercial usage.
 * Usage autorisé uniquement dans un cadre non-commercial.
 *
 * Version : 1.2
 *
 * Requires: jQuery 1.2+
 */
(function($)
{
	$.fn.CheckImg = function(img0, img1, path)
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
					var a = I(!GetChk($(this).prev()));
					$(this).attr('src', ImgArray[a]);
					$(this).prev()[0].checked = Boolean(a);

					if ($('#activitylist')) {
						$tch = $(this).prev(); 
						if($tch[0].checked == true) {
							if(nchecks.length + nacts.length == 6) {
								alert(txt_max_3_options);
								$tch.removeAttr('checked').next().attr('src', ImgArray[0]);
							} else {
								$(".textfield_2[value='']").eq(0).val($tch[0].value);
								nchecks.push($tch[0].value);
							}
						} else {
							nchecks.splice($.inArray($tch[0].value, nchecks), 1);
							sacts = $(".textfield_2");
							for(i=0; i<sacts.length; i++ ) {
								if ($tch[0].value.toLowerCase() == sacts[i].value.toLowerCase()) {
									sacts[i].value = "";
									break;
								}
							}
						}
					}
				}
			);

		return this.each(function(){});
	}
})(jQuery);