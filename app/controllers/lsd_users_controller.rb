class LsdUsersController < ApplicationController
  # AuthenticationSystem iis included in Application Controller instead
  include AuthenticatedSystem  

  protect_from_forgery :except => :create

  # GET /lsd_users/new
  def new
    if(!session[:user_id].nil?)
      redirect_to lsd_decisions_path
    else
      @lsd_user = LsdUser.new

      @yearArray = Array.new
      LsdUserprofile.birthday_year(@yearArray)
       
      @crumb = (t 'Breadcrumbs.user_registration')

      cookies[:ch_selected] = params[:ch].nil? ? "" : "?ch=#{params[:ch]}"

      respond_to do |format|
        format.html # new.html.erb
        format.json { render :text => "{\"result\" : [ { \"email\" : [ { \"type\" : \"string\", \"length\" : \"100\" } ], \"password\"   : [ { \"type\" : \"string\", \"length\" : \"15\" } ], \"publicname\" : [ { \"type\" : \"string\", \"length\" : \"20\" } ], \"gender\" : [ { \"male\" : \"opt_gender_male\", \"female\" : \"opt_gender_female\" } ], \"age\" : [ { \"date\" : [ { \"format\"   :   \"YYYY-MM-DD\" } ] } ], \"language\" : [ { \"english\" :   \"en-US\", \"spanish\" :   \"es-MX\" } ], \"country\"  : [ { \"Afghanistan\" :   \"opt_country_afghanistan\", \"Albania\"     :   \"opt_country_albania\", \"Algeria\"     :   \"opt_country_algeria\", \"American Samoa\" :   \"opt_country_american_samoa\", \"Andorra\"    :   \"opt_country_andorra\", \"Angola\"     :   \"opt_country_angola\", \"Anguilla\"   :   \"opt_country_anguilla\", \"Antigua and Barbuda\"    :   \"opt_country_antigua_and_barbuda\", \"Argentina\"  :   \"opt_country_argentina\", \"Armenia\"    :   \"opt_country_armenia\", \"Ascension Island\"   :   \"opt_country_ascension_island\", \"Australia\"  :   \"opt_country_australia\", \"Austria\"    :   \"opt_country_austria\", \"Azerbaijan\" :   \"opt_country_azerbaijan\", \"Bahamas\"    :   \"opt_country_bahamas\", \"Bahrain\"    :   \"opt_country_bahrain\", \"Bangladesh\" :   \"opt_country_bangladesh\", \"Barbados\"   :   \"opt_country_barbados\", \"Belarus\"    :   \"opt_country_belarus\", \"Belgium\"    :   \"opt_country_belgium\", \"Belize\"     :   \"opt_country_belize\", \"Benin\"      :   \"opt_country_benin\", \"Bermuda\"    :   \"opt_country_bermuda\", \"Bhutan\"     :   \"opt_country_bhutan\", \"Bolivia\"    :   \"opt_country_bolivia\", \"Bosnia and Herzegovina\" :   \"opt_country_bosnia_and_herzegovina\", \"Botswana\"   :   \"opt_country_botswana\", \"Brazil\"     :   \"opt_country_brazil\", \"British Indian Ocean Territory\" :   \"opt_country_british_indian_ocean_territory\", \"Brunei Darussalam\"  :   \"opt_country_brunei_darussalam\", \"Bulgaria\"   :   \"opt_country_bulgaria\", \"Burkina Faso\"   :   \"opt_country_burkina_faso\", \"Burundi\"    :   \"opt_country_burundi\", \"Cambodia\"   :   \"opt_country_cambodia\", \"Cameroon\"   :   \"opt_country_cameroon\", \"Canada\"     :   \"opt_country_canada\", \"Cape Verde\" :   \"opt_country_cape_verde\", \"Cayman Islands\" :   \"opt_country_cayman_islands\", \"Central African Republic\"   :   \"opt_country_central_african_republic\", \"Chad\"   :   \"opt_country_chad\", \"Chile\"  :   \"opt_country_chile\", \"China\"  :   \"opt_country_china\", \"Colombia\"   :   \"opt_country_colombia\", \"Comoros\"    :   \"opt_country_comoros\", \"Congo\"  :   \"opt_country_congo\", \"Cook Islands\"   :   \"opt_country_cook_islands\", \"Costa Rica\" :   \"opt_country_costa_rica\", \"Cote D Ivoire\"  :   \"opt_country_cote_d_ivoire\", \"Croatia\"    :   \"opt_country_croatia\", \"Cuba\"   :   \"opt_country_cuba\", \"Cyprus\" :   \"opt_country_cyprus\", \"Czech Republic\" :   \"opt_country_czech_republic\", \"Denmark\"    :   \"opt_country_denmark\", \"Djibouti\"   :   \"opt_country_djibouti\", \"Dominica\"   :   \"opt_country_dominica\", \"Dominican Republic\" :   \"opt_country_dominican_republic\", \"Ecuador\"    :   \"opt_country_ecuador\", \"Egypt\"      :   \"opt_country_egypt\", \"El Salvador\"    :   \"opt_country_el_salvador\", \"Equatorial Guinea\"  :   \"opt_country_equatorial_guinea\", \"Eritrea\"    :   \"opt_country_eritrea\", \"Estonia\"    :   \"opt_country_estonia\", \"Ethiopia\"   :   \"opt_country_ethiopia\", \"Falkland Islands\"   :   \"opt_country_falkland_islands\", \"Faroe Islands\"  :   \"opt_country_faroe_islands\", \"Federated States of Micronesia\" :   \"opt_country_federated_states_of_micronesia\", \"Fiji\"   :   \"opt_country_fiji\", \"Finland\"    : \"opt_country_finland\", \"France\" :   \"opt_country_france\", \"French Guiana\"  :   \"opt_country_french_guiana\", \"French Polynesia\"   :   \"opt_country_french_polynesia\", \"Gabon\"      :   \"opt_country_gabon\", \"Georgia\"    :   \"opt_country_georgia\", \"Germany\"    :   \"opt_country_germany\", \"Ghana\"      :   \"opt_country_ghana\", \"Gibraltar\"  :   \"opt_country_gibraltar\", \"Greece\"     :   \"opt_country_greece\", \"Greenland\"  :   \"opt_country_greenland\", \"Grenada\"    :   \"opt_country_grenada\", \"Guadeloupe\" :   \"opt_country_guadeloupe\", \"Guam\"       :   \"opt_country_guam\", \"Guatemala\"  :   \"opt_country_guatemala\", \"Guinea\"     :   \"opt_country_guinea\", \"Guinea Bissau\"  :   \"opt_country_guinea_bissau\", \"Guyana\"     :   \"opt_country_guyana\", \"Haiti\"      :   \"opt_country_haiti\", \"Honduras\"   :   \"opt_country_honduras\", \"Hong Kong\"  :   \"opt_country_hong_kong\", \"Hungary\"    :   \"opt_country_hungary\", \"Iceland\"    :   \"opt_country_iceland\", \"India\"      :   \"opt_country_india\", \"Indonesia\"  :   \"opt_country_indonesia\", \"Iran\"   :   \"opt_country_iran\", \"Iraq\"   :   \"opt_country_iraq\", \"Ireland\"    :   \"opt_country_ireland\", \"Isle of Man\"    :   \"opt_country_isle_of_man\", \"Israel\"     :   \"opt_country_israel\", \"Italy\"  :   \"opt_country_italy\", \"Jamaica\"    :   \"opt_country_jamaica\", \"Japan\"  :   \"opt_country_japan\", \"Jordan\" :   \"opt_country_jordan\", \"Kazakhstan\" :   \"opt_country_kazakhstan\", \"Kenya\"  :   \"opt_country_kenya\", \"Kiribati\"   :   \"opt_country_kiribati\", \"Korea (Peoples Republic of)\"    :   \"opt_country_korea_peoples_republic_of\", \"Korea (Republic of)\"  : \"opt_country_korea_republic_of\", \"Kuwait\" :   \"opt_country_kuwait\", \"Kyrgyzstan\" : \"opt_country_kyrgyzstan\", \"Laos\"   : \"opt_country_laos\", \"Latvia\" :   \"opt_country_latvia\", \"Lebanon\"    :   \"opt_country_lebanon\", \"Lesotho\"    :   \"opt_country_lesotho\", \"Liberia\"    :   \"opt_country_liberia\", \"Libya\"      :   \"opt_country_libya\", \"Liechtenstein\"  :   \"opt_country_liechtenstein\", \"Lithuania\"  :   \"opt_country_lithuania\", \"Luxembourg\" :   \"opt_country_luxembourg\", \"Macau\"  :   \"opt_country_macau\", \"Macedonia\"  :   \"opt_country_macedonia\", \"Madagascar\" :   \"opt_country_madagascar\", \"Malawi\"     :   \"opt_country_malawi\", \"Malaysia\"   :   \"opt_country_malaysia\", \"Maldives\"   :   \"opt_country_maldives\", \"Mali\"   :   \"opt_country_mali\", \"Malta\"  :   \"opt_country_malta\", \"Marshall Islands\"   :   \"opt_country_marshall_islands\", \"Martinique\" :   \"opt_country_martinique\", \"Mauritius\"  :   \"opt_country_mauritius\", \"Mayotte\"    :   \"opt_country_mayotte\", \"Mexico\"     :   \"opt_country_mexico\", \"Moldova\"    :   \"opt_country_moldova\", \"Monaco\"     :   \"opt_country_monaco\", \"Mongolia\"   :   \"opt_country_mongolia\", \"Montenegro\"     :   \"opt_country_montenegro\", \"Montserrat\" :   \"opt_country_montserrat\", \"Morocco\"    :   \"opt_country_morocco\", \"Mozambique\" :   \"opt_country_mozambique\", \"Myanmar\"    :   \"opt_country_myanmar\", \"Namibia\"    :   \"opt_country_namibia\", \"Nauru\"      :   \"opt_country_nauru\", \"Nepal\"      :   \"opt_country_nepal\", \"Netherlands\"    :   \"opt_country_netherlands\", \"Netherlands\"    :   \"opt_country_netherlands\", \"Netherlands Antilles\"   :   \"opt_country_netherlands_antilles\", \"New Caledonia\"  :   \"opt_country_new_caledonia\", \"New Zealand\"    :   \"opt_country_new_zealand\", \"Nicaragua\"  :   \"opt_country_nicaragua\", \"Niger\"  :   \"opt_country_niger\", \"Nigeria\"    :   \"opt_country_nigeria\", \"Niue\"   :   \"opt_country_niue\", \"Norfolk Island\" :   \"opt_country_norfolk_island\", \"Northern Mariana Islands\"   :   \"opt_country_northern_mariana_islands\", \"Norway\" :   \"opt_country_norway\", \"Oman\"   :   \"opt_country_oman\", \"Pakistan\"   :   \"opt_country_pakistan\", \"Palau\"  :   \"opt_country_palau\", \"Panama\" :   \"opt_country_panama\", \"Papua New Guinea\"   :   \"opt_country_papua_new_guinea\", \"Paraguay\"   :   \"opt_country_paraguay\", \"Peru\"   :   \"opt_country_peru\", \"Philippines\"    :   \"opt_country_philippines\", \"Pitcairn\"   :   \"opt_country_pitcairn\", \"Poland\"     :   \"opt_country_poland\", \"Portugal\"   :   \"opt_country_portugal\", \"Puerto Rico\"    :   \"opt_country_puerto_rico\", \"Qatar\"  :   \"opt_country_qatar\", \"Reunion\"    :   \"opt_country_reunion\", \"Romania\"    :   \"opt_country_romania\", \"Russian Federation\" :   \"opt_country_russian_federation\", \"Rwanda\"     :   \"opt_country_rwanda\", \"Saint Vincent and the Grenadines\"   :   \"opt_country_saint_vincent_and_the_grenadines\", \"San Marino\" :   \"opt_country_san_marino\", \"Sao Tome and Principe\"  :   \"opt_country_sao_tome_and_principe\", \"Saudi Arabia\"   :   \"opt_country_saudi_arabia\", \"Senegal\"    :   \"opt_country_senegal\", \"Serbia\"     :   \"opt_country_serbia\", \"Seychelles\" :   \"opt_country_seychelles\", \"Sierra Leone\"   :   \"opt_country_sierra_leone\", \"Singapore\"  :   \"opt_country_singapore\", \"Slovakia\"   :   \"opt_country_slovakia\", \"Slovenia\"   :   \"opt_country_slovenia\", \"Solomon Islands\"    :   \"opt_country_solomon_islands\", \"Somalia\"    :   \"opt_country_somalia\", \"South Africa\"   :   \"opt_country_south_africa\", \"South Georgia\"  :   \"opt_country_south_georgia\", \"Spain\"  :   \"opt_country_spain\", \"Sri Lanka\"  :   \"opt_country_sri_lanka\", \"St. Kitts and Nevis\"    :   \"opt_country_st_kitts_and_nevis\", \"St. Lucia\"  :   \"opt_country_st_lucia\", \"St. Pierre and Miquelon\"    :   \"opt_country_st_pierre_and_miquelon\", \"Sudan\"  :   \"opt_country_sudan\", \"Suriname\"   :   \"opt_country_suriname\", \"Swaziland\"  :   \"opt_country_swaziland\", \"Sweden\" :   \"opt_country_sweden\", \"Switzerland\"    :   \"opt_country_switzerland\", \"Syrian Arab Republic\"   :   \"opt_country_syrian_arab_republic\", \"Taiwan\"     :   \"opt_country_taiwan\", \"Tajikistan\" :   \"opt_country_tajikistan\", \"Tanzania\"   :   \"opt_country_tanzania\", \"Thailand\"   :   \"opt_country_thailand\", \"The Gambia\" :   \"opt_country_the_gambia\", \"Togo\"   :   \"opt_country_togo\", \"Tokelau\"    :   \"opt_country_tokelau\", \"Tonga\"  :   \"opt_country_tonga\", \"Trinidad and Tobago\"    :   \"opt_country_trinidad_and_tobago\", \"Tunisia\"    :   \"opt_country_tunisia\", \"Turkey\"     :   \"opt_country_turkey\", \"Turkmenistan\"   :   \"opt_country_turkmenistan\", \"Turks and Caicos Islands\"   :   \"opt_country_turks_and_caicos_islands\", \"Tuvalu\" :   \"opt_country_tuvalu\", \"Uganda\" :   \"opt_country_uganda\", \"Ukraine\"    :   \"opt_country_ukraine\", \"United Arab Emirates\"   :   \"opt_country_united_arab_emirates\", \"United Kingdom\" :   \"opt_country_united_kingdom\", \"United States\"  :   \"opt_country_united_states\", \"Uruguay\"    :   \"opt_country_uruguay\", \"Uzbekistan\" :   \"opt_country_uzbekistan\", \"Vanuatu\"    :   \"opt_country_vanuatu\", \"Venezuela\"  :   \"opt_country_venezuela\", \"Viet Nam\"   :   \"opt_country_viet_nam\", \"Virgin Islands (U.K.)\"  :   \"opt_country_virgin_islands_uk\", \"Virgin Islands (U.S.)\"  :   \"opt_country_virgin_islands_us\", \"Wallis and Futuna Islands\"  :   \"opt_country_wallis_and_futuna_islands\", \"Western Samoa\"  :   \"opt_country_western_samoa\", \"Yemen\"  :   \"opt_country_yemen\", \"Yugoslavia\" :   \"opt_country_yugoslavia\", \"Zaire\"  :   \"opt_country_zaire\", \"Zambia\" :   \"opt_country_zambia\", \"Zimbabwe\"   :   \"opt_country_zimbabwe\" } ], \"zipcode\" : [ { \"type\" : \"string\", \"length\"   :  \"10\" } ], \"city\" : [ { \"type\" : \"string\", \"length\" : \"100\" } ] } ], \"status\" : \"200\" }" }
      end #ned respond
    end #end if session
  end

  # GET /lsd_users/edit/#
  def edit
    if(session[:user_id].nil?)
      redirect_to "/"
    else
      @crumb = (t 'Breadcrumbs.user_edit')
      @dont_show_form = false
     (@dont_show_form = true) if params[:id].to_s != session[:user_id].to_s

      @lsd_user = LsdUser.find(params[:id])
      @lsd_user_profile = LsdUserprofile.find(params[:id])

      if !params[:result].nil?
        bad_pass = ""
        bad_pass = "Your Password Is Incorrect" if !params[:pass].nil?
        bad_pass = "Your Login Already Exists or is Incorrect." if !params[:login].nil?

        @_error = "Your data cannot be save! Please fill the form again. " + bad_pass
      end

      @yearArray = Array.new
      LsdUserprofile.birthday_year(@yearArray)

      respond_to do |format|
        format.html #linkaccount.html.erb
      end
    end
  end
  
  # GET /lsd_users/show/forgotpassword
  def forgotpassword

    @yearArray = Array.new
    LsdUserprofile.birthday_year(@yearArray)

    flash[:notice] = ""    
    @crumb = (t 'Breadcrumbs.forgot_password')
  end    

  # POST /lsd_users
  def create
    #----new jucachap [parametros GET enviados desde conexion movil]
    if params[:disp].nil? #&& params[:key].nil?
      verify_authenticity_token
    end
    #----end jucachap

    cookies.delete :auth_token
    #forget password option
    if(!params[:emailpassword].nil? && params[:emailpassword]=="1")
      @lsd_user = LsdUser.find_by_login(params[:lsd_user][:login])
      if(!@lsd_user.nil?)
            @user_hash = Hash.new
            @user_hash["pswd"] = LsdUser.rand_password
            @user_hash["login"] = @lsd_user.login
            @user_hash["salt"] = ""
            session[:locale] = session[:locale] || I18n.default_locale
            LsdEmailer.deliver_forgotpassword(@lsd_user.login, @user_hash["login"], @user_hash["pswd"], "#{t 'Emailer.forgotpassword.txt_subject'}", session[:locale], "#{t 'section.app_name'}")            
            
            @lsd_user.user_password = LsdUser.encrypt_updatepswd(@user_hash)
            @lsd_user.salt = @user_hash["salt"]
            @lsd_user.save(false) #does not do validations
            flash[:forgotPswdEmail] = (t 'Emailer.forgotpassword.txt_notitication')
            redirect_to new_lsd_session_path
      else #life profile does not exist
        flash[:notice] = (@lsd_user.nil?) ? (t 'Emailer.forgotpassword.txt_information_not_found') : "username does not have account profile"
        @crumb = (t 'Breadcrumbs.forgot_password')
        respond_to do |format|
          format.html { render :action => "forgotpassword" }
        end
      end  
    else
      #create new 
      # protects against session fixation attacks, wreaks havoc with request forgery protection.
      params[:lsd_user][:activationcode] = LsdUser.make_activation_code      
      @lsd_user = LsdUser.new(params[:lsd_user])      
      respond_to do |format|
        if @lsd_user.save                   
          self.current_lsd_user = @lsd_user
          
          #create user public name
          @lsd_userprofile = LsdUserprofile.new(params[:lsd_userprofile])
          @lsd_userprofile.id = @lsd_user.id
          @lsd_userprofile.save
            
          #----new IPHONE(jucachap): Los datos ppales para el perfil son asignados automaticamente
          if params[:disp] == "iphone" #El key pasado por GET podria ser el User Agent de Iphone
            i_code = "i" + LsdUser.make_code_iphone[0, 18] + "-#{@lsd_user.id}" #crea codigo de session para iphone
            LsdUser.update_all("activationcode = '#{i_code.to_s}'", :id => @lsd_user.id) #se asigna el codigo al campo activationcode

            format.json { render :text => "{ \"result\" : [ { \"sid\" : \"#{i_code}\" } ], \"status\" :  \"200\" }", :status => "200" }
          else
          #--end IPHONE(jucachap)
          
            LsdEmailer.deliver_welcome(params[:lsd_user][:login],params[:lsd_user][:login],params[:lsd_user][:password], params[:lsd_user][:activationcode], "#{I18n.t 'Emailer.welcome.subject'}", params[:lsd_user][:user_lang], "#{I18n.t 'section.app_name'}")
            #LsdEmailer.deliver_newusernotification(params[:lsd_user][:login])
            #session information
           session[:user_login] = params[:lsd_user][:login]
           session[:user_id] = @lsd_user.id
           
           session[:locale] = (!params[:locale].nil?) ? params[:locale] : I18n.locale
           session[:user_publicname] = params[:lsd_userprofile][:up_publicname]
             
           cookies[:lang_token] = { :value => "#{session[:locale]}", :expires => self.current_lsd_user.remember_token_expires_at }              
           cookies[:blog_token] = { :value => "#{session[:user_publicname]}&&#{session[:user_id]}", :expires => 1.week.from_now.utc } #for blog user identification
           cookies[:user_token] = { :value => "#{params[:login]}", :expires => 3.week.from_now.utc } #email

           @ch = ""
           if !cookies[:ch_selected].nil?
             @ch = cookies[:ch_selected].to_s
             cookies.delete :ch_selected
           end
           format.html { redirect_to "/lsd_decisions/new" + @ch }

          end #end IPHONE(jucachap)
        else

          #new IPHONE(jucachap)
          if params[:disp] == "iphone" #&& !params[:key].nil? #El key pasado por GET podria ser el User Agent de Iphone
            result_code = LsdUser.find_by_login(params[:lsd_user][:login]).nil? ? "" : ", \"code\" : \"1\""
            format.json { render :text => "{ \"result\" : [ { \"status\" :  \"500\" #{result_code} } ] }", :status => "500" }
          else# end IPHONE(jucachap)        
            @yearArray = Array.new
            LsdUserprofile.birthday_year(@yearArray)  
            
            @crumb = (t 'Breadcrumbs.user_registration')
            format.html { render :action => "new" }
          end
          
        end #end if
      end #end respond_to
   end #end else if :emailpassword   
  end #end def create

  #PUT /lsd_users/update
  def update
    respond_to do |format|
      #se revisa que el password no sea nulo y se haya escrito bien
      if params[:lsd_user][:password].strip != "" && params[:lsd_user][:password_confirmation].strip != "" && params[:lsd_user][:password] == params[:lsd_user][:password_confirmation]
        #se revisa que el login de usuario no exista ya en la BD
        if params[:lsd_user][:login].strip != "" && params[:lsd_user][:login] =~ /^([^@\s]+)@((?:[-a-z0-9]+\.)+[a-z]{2,})$/i
          if LsdUser.exists?(:login => "#{params[:lsd_user][:login]}") 
            @lsd_user_in_db = LsdUser.authenticate(params[:lsd_user][:login], params[:lsd_user][:password])
            if(!@lsd_user_in_db.nil? && @lsd_user_in_db.state=="active" && !session[:user_fb_uid].nil?)

              @lsd_user_in_db.facebook_user_id = session[:user_fb_uid]
              if @lsd_user_in_db.save(false)
                @lsd_user_to_del = LsdUser.find(params[:id])
                @lsd_user_to_del.destroy
                #session information
                session[:user_login] = params[:lsd_user][:login]
                @lsd_user_id = LsdUser.find_by_login(params[:lsd_user][:login])
                session[:user_id] = @lsd_user_id.id
  
                @profile = LsdUserprofile.getresumerecord(session[:user_id])
                session[:locale] = (params[:locale].nil?) ? @profile.up_language : params[:locale]
                session[:user_publicname] = @profile.up_publicname
                session[:user_codepromo] = @profile.up_promo_code
  
                cookies[:lang_token] = { :value => "#{session[:locale]}", :expires => @lsd_user_in_db.remember_token_expires_at }
                cookies[:blog_token] = { :value => "#{session[:user_publicname]}&&#{session[:user_id]}", :expires => 1.week.from_now.utc } #for blog user identification
                cookies[:user_token] = { :value => "#{params[:lsd_user][:login]}", :expires => 3.week.from_now.utc } #email

                @ch = ""
                if !cookies[:ch_selected].nil?
                  @ch = cookies[:ch_selected].to_s
                  cookies.delete :ch_selected
                end
                format.html { redirect_to "/lsd_decisions/new"+@ch} #{render :text => "ok"}
              else
                flash[:notice_user] = (t 'Alerts.txt_save_user_error') #"error: user does not be saved"
                format.html { redirect_to "/lsd_users/edit/#{params[:id]}"} #{render :text => "ok"}
              end
            else
              flash[:notice_user] = (t 'Alerts.txt_update_user_error') #"error: user does not be saved"
              format.html { redirect_to "/lsd_users/edit/#{params[:id]}" }
            end
          else  #create new user         
            @user_hash = Hash.new
            @user_hash["pswd"] = params[:lsd_user][:password]
            @user_hash["login"] = params[:lsd_user][:login]
            @user_hash["salt"] = ""

            @lsd_user = LsdUser.find(params[:id])
            @lsd_user.user_password = LsdUser.encrypt_updatepswd(@user_hash)
            @lsd_user.salt = @user_hash["salt"]
            @lsd_user.login = params[:lsd_user][:login]
            @lsd_user.user_hearaboutus = params[:lsd_user][:user_hearaboutus]

            if @lsd_user.save(false)
              session[:user_login] = @lsd_user.login
              @lsd_user_profile = LsdUserprofile.find(params[:id])
              @lsd_user_profile.up_publicname = params[:lsd_userprofile][:up_publicname]
              if @lsd_user_profile.save
                session[:user_publicname] = "#{@lsd_user_profile.up_publicname}"

                @ch = ""
                if !cookies[:ch_selected].nil?
                  @ch = cookies[:ch_selected].to_s
                  cookies.delete :ch_selected
                end
                format.html { redirect_to "/lsd_decisions/new"+@ch} #{render :text => "ok"}
              else
                flash[:notice_user] = (t 'Alerts.txt_save_userprofile_error') #"error: user does not be saved"
                format.html { redirect_to "/lsd_users/edit/#{params[:id]}" }
              end
            else
              flash[:notice_user] = (t 'Alerts.txt_save_user_error') #"error: user does not be saved"
              format.html { redirect_to "/lsd_users/edit/#{params[:id]}" }
            end
          end
        else
          flash[:notice_user] = (t 'Alerts.txt_valid_email') #"error: login already exist"
          format.html { redirect_to "/lsd_users/edit/#{params[:id]}" }
        end
      else
        flash[:notice_user] = (t 'Alerts.txt_password_alfanumeric') #"error: pass must be alfanumeric"
        format.html { redirect_to "/lsd_users/edit/#{params[:id]}" }
      end
    end
  end
    
    
    #GET /activate/activationcode
  def activate    
    self.current_lsd_user = LsdUser.find_and_activate(params[:activation_code])
      session[:user_login] = current_lsd_user.login 
      session[:user_id] = current_lsd_user.id      
      session[:locale] = current_lsd_user.user_lang
      redirect_to lsd_userprofiles_path+"/new"
    rescue LsdUser::ActivationCodeNotFound
      flash[:notice] = "2" #activation code does not found
      redirect_to lsd_users_path+'/show/activatemessage'
    rescue LsdUser::AlreadyActivated
      flash[:notice] = (t 'section.Register.txt_msg_account_already_activated')
      redirect_to new_lsd_session_path
  end #end def activate
    
end #end LsdUsersController
