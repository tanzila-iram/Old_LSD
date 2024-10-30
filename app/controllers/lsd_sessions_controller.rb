# This controller handles the login/logout function of the site.  
class LsdSessionsController < ApplicationController
  # Be sure to include AuthenticationSystem in Application Controller instead
  include AuthenticatedSystem

  protect_from_forgery :except => [:create, :xd_receiver]
  
  # GET /lsd_sessions/new
  def new
    @simonbubble = !flash[:loginunsucess].nil? && flash[:loginunsucess]==1 ? (t 'section.SimonBubble.login_wrongpassword') : (!flash[:checksession].nil? ? (t 'section.SimonBubble.login_checksession') : "")
    @pagetitle = !flash[:loginunsucess].nil? && flash[:loginunsucess]==1 ? (t 'section.Login.msg_logged_unsuccessfully') : (t 'topbar.sign_in')
    @text = !flash[:loginunsucess].nil? && flash[:loginunsucess]==1 ? (t 'section.Login.txt_msg_check_capslock_key') : (!flash[:checksession].nil? ? (t 'section.Login.txt_msg_checksession') : (t 'section.Login.txt_msg_login'))
    @Breadcrumbs = !flash[:loginunsucess].nil? && flash[:loginunsucess]==1 ? (t 'Breadcrumbs.session_verifyuser') : (t 'topbar.sign_in')

    cookies[:tocommentsback] = lsd_decisions_path + "/new?ch=#{params[:ch]}" if !params[:ch].nil?
    if (!params[:from].nil? && params[:from].to_s == "viewcomments")
      @lsd_decision = LsdDecision.find(params[:de])
      #puts @lsd_decision.inspect
      cookies[:tocommentsback] = "/decision-making/"+(@lsd_decision.lsd_checklist_id.to_i == 0 ? (@lsd_decision.d_language.to_s=="en-US" ? "help-me-decide" : "ayudame-a-decidir") : "#{@lsd_decision.d_name.to_s.strip.gsub(/COPY-/, "").gsub(/\s/, "-").gsub(/[^\w-]/, '').downcase}")+"/#{params[:de]}"
    end

    #agregado por jucachap
    respond_to do |format|
      format.html # new.html.erb
      format.json { render :text => "{ \"result\" : [ { \"email\" : [ { \"type\" : \"string\", \"length\" : \"100\" } ], \"password\"  : [ { \"type\" : \"string\", \"length\" : \"15\" } ] } ], \"status\" : \"200\" }" }
    end #ned respond
    #fin.agregado
  end

  # POST /lsd_sessions
  def create

    conex_faceb = request.env["HTTP_REFERER"].to_s.split("/")
    #puts test_res[2]
    #puts test_res[3]
    puts conex_faceb.inspect

    #----new jucachap [si no existen los parametros por GET se debera verificar el token]
    conex_faceb = request.env["HTTP_REFERER"].to_s
    #valida la autenticacion hecha desde facebook
    if !conex_faceb.nil? && (conex_faceb.include? "http://apps.facebook.com/letsimondecide/")
      params[:disp] = "facebook" if params[:disp].nil?
    end

    if params[:disp].nil?
      verify_authenticity_token
    end
    #----end jucachap

    
    self.current_lsd_user = LsdUser.authenticate(params[:login], params[:password])
    #puts self.current_lsd_user.inspect
      if logged_in?
        if(self.current_lsd_user.state=="active")
           #remember me option
           if(!params[:rememberme].nil? && params[:rememberme]=="1")
             self.current_lsd_user.remember_me           
             cookies[:auth_token] = { :value => self.current_lsd_user.remember_token , :expires => self.current_lsd_user.remember_token_expires_at }
           end
           
           #session information
           session[:user_login] = params[:login]
           @lsd_user_id = LsdUser.find_by_login(params[:login])
           session[:user_id] = @lsd_user_id.id
           
           @profile = LsdUserprofile.getresumerecord(session[:user_id])
           if(!@profile.nil?)
              session[:locale] = (params[:locale].nil?) ? @profile.up_language : params[:locale]
              session[:user_publicname] = @profile.up_publicname
              session[:user_codepromo] = @profile.up_promo_code
              
              cookies[:lang_token] = { :value => "#{session[:locale]}", :expires => self.current_lsd_user.remember_token_expires_at }              
              cookies[:blog_token] = { :value => "#{session[:user_publicname]}&&#{session[:user_id]}", :expires => 1.week.from_now.utc } #for blog user identification
              cookies[:user_token] = { :value => "#{params[:login]}", :expires => 3.week.from_now.utc } #email

              #----new jucachap
              if params[:disp] == "iphone" #El disp pasado por GET podria ser el User Agent de Iphone
                #render :text => "{ \"result\" : [ { \"status\" :  \"200\", \"sid\" : \"#{session.session_id}\" } ] }", :status => "200"

                if @lsd_user_id.state.to_s == "active"
                  i_code = "i" + LsdUser.make_code_iphone[0, 18] + "-#{session[:user_id]}"
                  LsdUser.update_all("activationcode = '#{i_code.to_s}'", :id => session[:user_id])
                  render :text => "{ \"result\" : [ {\"sid\" : \"#{i_code}\" } ], \"status\" :  \"200\" }", :status => "200"
                else
                  render :text => "{ \"result\" : [ { \"status\" : \"500\", \"code\" : \"5\" } ] }", :status => "500"
                end
                reset_session #elimina la session inmediatamente creada
              else
              #--end jucachap
              
                if(@lsd_user_id.user_sectioncomeback.to_s != "lsd_lifeprofiles")
                    redirect_to "/"+@lsd_user_id.user_sectioncomeback.to_s+"/"+session[:user_id].to_s+"/edit"
                else
                    if !cookies[:tocommentsback].nil?
                        temp = cookies[:tocommentsback]
                        cookies.delete :tocommentsback
                        redirect_to temp
                    else
                      redirect_to lsd_decisions_path
                    end
                end

              #--new jucachap
              end
              #--end jucachap
              
           else #lsdUserprofile
             session[:locale] = (params[:locale].nil?)? "en-US" : params[:locale]
             session[:user_publicname] = ""
             redirect_to lsd_userprofiles_path+"/new"
           end
        else #user not active
          flash[:notice] = "1" #account not activated
          redirect_to lsd_users_path+'/show/activatemessage'
        end #end if logged
      else #no login
        if self.current_lsd_user.nil?
          flash[:alert] = "User does not exist. Please check your login credentials or Register."
        end        
         #----new jucachap
         if params[:disp] == "iphone"
            render :text => "{ \"result\" : [ { \"status\" : \"500\" } ] }", :status => "500"
         else
         #----end jucachap

            flash[:loginunsucess] = 1
            flash[:actuallogin] = params[:login]
            redirect_to new_lsd_session_path #render :action => 'new'  dejar el render era colocar el codigo del new en el html

         #----new jucachap
         end
         #----end jucachap
         
      end #end if logged
  end

  # DELETE /lsd_session/1
  def destroy
    self.current_lsd_user.forget_me if logged_in? #cuando se tiene el token de recordar usuario
    cookies.delete :auth_token
    cookies.delete :blog_token
    cookies.delete :ch_selected
    reset_session
    redirect_to "/" 
  end

  def xd_receiver
    
    respond_to do |format|
      format.html { render :text => "<!DOCTYPE html PUBLIC \"-//W3C//DTD XHTML 1.0 Strict//EN\" \"http://www.w3.org/TR/xhtml1/DTD/xhtml1-strict.dtd\"><html xmlns=\"http://www.w3.org/1999/xhtml\"><head><title>xd</title></head><body><script src=\"http://static.ak.facebook.com/js/api_lib/v0.4/XdCommReceiver.js\" type=\"text/javascript\"></script></body></html>" }
    end
  end

  def fb_session
      uid_user_fb = params[:fb_uid]
      response = "0"

      @user_fb = LsdUser.find(:first, :conditions => ["facebook_user_id = ?",uid_user_fb])

      if !@user_fb.nil?
          #find user by "facebook_user_id" field
          if @user_fb.login == "#{@user_fb.facebook_user_id}@fbconnect.com"
            response = "#{@user_fb.id}"
          else
            if !cookies[:ch_selected].nil? && cookies[:ch_selected] != ""
              response = "#{cookies[:ch_selected]}"
              cookies.delete :ch_selected
            else
              response = "-1"
            end
          end
          #find publicname of user
          @user_fb_public_name = LsdUserprofile.find(@user_fb.id)
          #end
          session[:user_login] = @user_fb.login
          session[:user_id] = @user_fb.id
          session[:locale] = @user_fb.user_lang
          session[:user_publicname] = @user_fb_public_name.up_publicname #"#{params[:fb_name]}"
          session[:user_fb_uid] = params[:fb_uid]
      else
          #create a new user
          @lsd_user = LsdUser.new
          @lsd_user.login = "#{uid_user_fb}@fbconnect.com"
          @lsd_user.password = "sol123"
          @lsd_user.salt = "2044404add338d10e1a602fe92aabe75733e7111"
          @lsd_user.user_lang = "#{params[:fb_locale]}"
          @lsd_user.user_hearaboutus = "opt_hear_about_facebook"
          @lsd_user.state = "active"
          @lsd_user.facebook_user_id = uid_user_fb
          
          if @lsd_user.save

            @lsd_userprofile = LsdUserprofile.new
            @lsd_userprofile.id = @lsd_user.id
            @lsd_userprofile.up_publicname = "#{params[:fb_name]}"
            @lsd_userprofile.up_firstname = "#{params[:fb_fn]}"
            @lsd_userprofile.up_lastname = "#{params[:fb_ln]}"
            @lsd_userprofile.up_countrycode = "opt_country_united_states" #por defecto se asigna: country = USA
            @lsd_userprofile.up_gender = params[:fb_sex].to_s == "female" ? "opt_gender_female" : "opt_gender_male"
            @lsd_userprofile.up_birthday = params[:fb_birthday]
            @lsd_userprofile.up_language = @lsd_user.user_lang
            if @lsd_userprofile.save
              session[:user_login] = @lsd_user.login
              session[:user_id] = @lsd_user.id
              session[:locale] = @lsd_user.user_lang
              session[:user_publicname] = "#{@lsd_userprofile.up_publicname}"
              session[:user_fb_uid] = params[:fb_uid]

              #cookies para blog
              cookies[:lang_token] = { :value => "#{session[:locale]}", :expires => @lsd_user.remember_token_expires_at }
              cookies[:blog_token] = { :value => "#{session[:user_publicname]}&&#{session[:user_id]}", :expires => 1.week.from_now.utc } #for blog user identification
              cookies[:user_token] = { :value => "#{params[:user_login]}", :expires => 3.week.from_now.utc } #email
            end
          end
          response = "#{session[:user_id]}"
      end

    respond_to do |format|
      format.html { render :text => response }
    end
  end

  def fb_linkaccounts

    uid_user_fb = params[:fb_uid]
    response = "0"

    if !session[:user_id].nil?
      @fb_user = LsdUser.find(session[:user_id])
      if @fb_user.facebook_user_id.nil? || @fb_user.facebook_user_id.to_s == ""
        @fb_user.facebook_user_id = uid_user_fb
        @fb_user.save(false)
        response = "#{session[:user_id]}"
      end
    end
    
    respond_to do |format|
      format.html { render :text => response }
    end
  end

end
