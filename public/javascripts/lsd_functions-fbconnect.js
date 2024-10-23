
$(document).ready(function (){

    /* Facebook Connect Init */
    // FB.init("f21bfa84ca4cb29f57e8c7fb2ac3bae2"); //maga application
    if (typeof FB !== 'undefined') {
      FB.init("64ed5e3d4463935477114f1dd585cd85"); //LSD App
      console.log('FB SDK initialized for LSD App.');
    } else {
        console.log('FB SDK not loaded.');
    }
});


function auth_using_fb() {

  //get the users data from FB
  var fb_uid = FB.Facebook.apiClient.get_session().uid;
  var viewer = FB.Facebook.apiClient.fql_query(
      'SELECT first_name, last_name, name, sex, birthday, birthday_date, locale, profile_url FROM user WHERE uid='+fb_uid,
      function(results) {
        var lang = results[0].locale.split("_");
        var locale = "";
        var sex = "";
        var date_fb = new Array();

        if (lang[0] == "es"){
          locale = "es-MX";
        }
        else{
          locale = "en-US";
        }
        if (results[0].sex != ''){
          sex = results[0].sex;
        }
        if (results[0].birthday_date != null){
          if(results[0].birthday_date.length == 10){
            date_fb = results[0].birthday_date.split("/");
            /*alert(date_fb[2] + '-' + date_fb[0] + '-' + date_fb[1]);*/
          }
          else{
            //alert('incomplete date!');
            date_fb[0] = '01';
            date_fb[1] = '01';
            date_fb[2] = '1900';
          }
        }
        else{
          date_fb[0] = '01';
          date_fb[1] = '01';
          date_fb[2] = '1900';
        }

        //alert('birth1: ' + results[0].birthday + ' birth2: ' +results[0].birthday_date + ' sex: ' + results[0].sex);
        update_userbox( fb_uid,
                        results[0].first_name,
                        results[0].last_name,
                        results[0].name,
                        sex,
                        results[0].profile_url,
                        date_fb[2] + '-' + date_fb[0] + '-' + date_fb[1],
                        locale,
                        'FB.Connect.logoutAndRedirect("./");return false;');
                        //alert('results: '+ date_fb[2] + '-' + date_fb[0] + '-' + date_fb[1]);*/
      }
  );
}

//Generic updates #userbox with info retrieved
//from services
function update_userbox(fb_uid, first_name, last_name, name, sex, url, birthday, locale, logout) {
  $.get("/fb_session", { fb_uid: fb_uid, fb_fn: first_name, fb_ln: last_name, fb_name: name, fb_sex: sex, fb_birthday: birthday, fb_locale: locale
			 },
			 function (data){
				 if(data!="0"){
                                   if(data == "-1"){
                                      window.location = "/lsd_decisions/new";
                                   }else{
                                       if(data.substring(0,1) == "?"){
                                          window.location = "/lsd_decisions/new"+data;
                                       }else{
                                          window.location = "/lsd_users/edit/"+data;
                                       }
                                   }
				 }
				 else{
                                    alert("unknown error");
				 }
			 } //end function
		 ); //end get

}

function link_using_fb(){
    var fb_uid = FB.Facebook.apiClient.get_session().uid;

    $.get("/lsd_sessions/fb_linkaccounts", { fb_uid: fb_uid},
          function(data){
              if(data != "0"){
                  window.location = '/lsd_userprofiles/'+data+'/edit';
              }
              else{
                  alert("unknow error");
              }
          });

}
