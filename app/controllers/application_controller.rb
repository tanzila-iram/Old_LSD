# Filters added to this controller apply to all controllers in the application.
# Likewise, all the methods added will be available for all controllers.

class ApplicationController < ActionController::Base
  # Be sure to include AuthenticationSystem in Application Controller instead
  include AuthenticatedSystem
  
  helper :all # include all helpers, all the time  

  # See ActionController::RequestForgeryProtection for details
  # Uncomment the :secret if you're not using the cookie session store
  protect_from_forgery # :secret => '5ef7d6225e89038d863e7b6a560ca3bc'
  
  # See ActionController::Base for details 
  # Uncomment this to filter the contents of submitted sensitive data parameters
  # from your application log (in this case, all fields with names like "password"). 
  # filter_parameter_logging :password
  
  before_filter  :set_locale, :login_from_cookie
  
  def set_locale
    # update session if passed
    session[:locale] = params[:locale] if params[:locale] && LOCALES_AVAILABLE.include?("#{params[:locale]}")
    
    #navigator accepted languages
    http_acepted_language=I18n.default_locale
    temp = request.env['HTTP_ACCEPT_LANGUAGE'].nil? ? nil : (request.env['HTTP_ACCEPT_LANGUAGE'].split ";")[0]
    if !temp.nil?
      http_acepted_language_array=temp.split "," #get only the language codes in array
      http_acepted_language_array.each {|accept_lang|
        if (accept_lang.split "-")[0] == "en" 
          http_acepted_language = "en-US"
          break;
        else
          if (accept_lang.split "-")[0] == "es" 
            http_acepted_language = "es-MX"                                     
            break;
          end        
        end
      }
    end
  
    
    # set locale based on session or default
    I18n.locale = session[:locale] || cookies[:lang_token] || http_acepted_language
    I18n.load_path += Dir[ File.join(RAILS_ROOT, 'config', 'locales', '*.{rb,yml}') ]
    
    if(!params[:userprofile].nil? && params[:userprofile]=="1")  #if user has no userprofile return there 
        redirect_to new_lsd_userprofile_path      
    #else
     # if(!params[:locale].nil? && !session[:user_id].nil? && !session[:user_decisionNavigation].nil?)
     #   redirect_to lsd_decisions_path
     # end
    end
  end #end set_locale

  #---------------------------------------------------------------------------------------------------------------------------
  private
  #verify if the user session exist If nor go to home
  def verifyuser

    if params[:sid].nil? #se verifica parametro pasado por GET

      if session[:user_id].nil? #se verifica si se autentico entonces por el web-site
        redirect_to (t 'Emailer.simonURL')
      else
        check = LsdUser.checkSession(session[:user_id], (t 'Emailer.simonURL'))
        if( check == 0)
          ""
        else
          flash[:checksession]=1
          redirect_to (check)
        end
      end

    else

      #test
      values_login = params[:sid].to_s.split("-")
      @cod_verify_iphone = values_login[0]
      params[:sid] = values_login[1]

      #verifica que el usuario sea activo y exista
      @lsd_user = LsdUser.find_by_id(params[:sid])
      #verifica que la decision exista
      lsddecision = "no_object"
      lsddecision = LsdDecision.find_by_id(params[:dec_id]) if !params[:dec_id].nil?
      #verifica que la decision pertenezca al usuario que se autentico
      assoc_decisionanduser = true
      assoc_decisionanduser = LsdDecision.exists?(["id = ? and lsd_users_id = ?", params[:dec_id], params[:sid]]) if !params[:dec_id].nil?

      #puts "pertencen? : " + assoc_decisionanduser.inspect

      if( params[:disp] == "iphone" && params[:sid].strip != "" && (@lsd_user.activationcode.to_s == "#{@cod_verify_iphone}-#{params[:sid]}" ? true : false))
        if lsddecision.nil? # la decision no existe
          render :text => "{\"result\" : [ { \"status\" : \"500\", \"code\" : \"7\" } ] }"
          false
        elsif !assoc_decisionanduser # la decision existe pero no le pertenece al usuario logeado
          render :text => "{\"result\" : [ { \"status\" : \"500\", \"code\" : \"8\" } ] }"
          false
        else
          true
        end
      else
        #flash[:checksession]=1
        #redirect_to (check)
        render :text => "{\"result\" : [ { \"status\" : \"500\", \"code\" : \"4\" } ] }"
        false
      end

    end

  end #end verifyuser

  #---------------------------------------------------------------------------------------------------------------------------
  protected
  # Called from #current_user.  Finaly, attempt to login by an expiring token in the cookie.
   def login_from_cookie
     if session[:user_id].nil? 
       user = cookies[:auth_token] && LsdUser.find_by_remember_token(cookies[:auth_token])
       if user && user.remember_token?
         user.remember_me
         cookies[:auth_token] = { :value => user.remember_token, :expires => user.remember_token_expires_at }
         self.current_lsd_user = user
         session[:user_login] = user.login                             
         session[:user_id] = user.id         
         @profile = LsdUserprofile.getresumerecord(user.id)
         if(!@profile.nil?)
              session[:locale] = (params[:locale].nil?) ? @profile.up_language : params[:locale]
              session[:user_publicname] = @profile.up_publicname
              cookies[:lang_token] = { :value => "#{session[:locale]}", :expires => 2.weeks.from_now.utc }
              cookies[:blog_token] = { :value => "#{session[:user_publicname]}&&#{session[:user_id]}", :expires => 1.week.from_now.utc }
              redirect_to lsd_decisions_path
         else #lsdUserprofile
             session[:locale] = (params[:locale].nil?)? "en-US" : params[:locale]
             session[:user_publicname] = ""             
             redirect_to lsd_userprofiles_path+"/new"
         end                         
       end       
     end     
  end

end
