class LsdEmailerController < ApplicationController    
  before_filter :verifyuser , :except => [:sendgemail]
  
  def recommendsimon
    email_title = "#{t 'Emailer.recommendothers.txt_title'}"
    subject = " #{t 'Emailer.recommendothers.txt_subject'}"    
    username = session[:user_publicname]
    
    email = params[:email]
    recipient = Array.new
    emails_temp = email[:to].split(",")
    for i in 0 .. emails_temp.size-1 do
        recipient.push(emails_temp[i].to_s)  #["bill@microsoft.com", "steve@apple.com"]
    end
    
    message = email[:fkmsg]
        
    LsdEmailer.deliver_recommendOthers(recipient, subject, message, email_title, session[:locale], username, "#{t 'Emailer.email_from_name'}")
    
    flash[:emailok] = 1
 
    return if request.xhr?
    redirect_to lsd_decisions_path

   end #end recommendsimon

  #GET /lsd_emailer/new/lifeprofile
  def lifeprofile
    recipient = Array.new
    emails_temp = params[:email][:to].split(",")
    for i in 0 .. emails_temp.size-1 do
        recipient.push(emails_temp[i].to_s)  #["bill@microsoft.com", "steve@apple.com"]
    end
    
    params[:email][:subject] = session[:user_publicname] +" #{t 'section.Life_Profile.txt_title_send_email_subject'}"
    params[:email][:from] = (t 'Emailer.email_from_name') + "<no-reply@letsimondecide.com>"
    LsdEmailer.deliver_lifeprofile(recipient, params[:email], session[:user_id], session[:locale], session[:user_publicname],LsdUser.find(session[:user_id], :select=>["login"]).login)
    
    flash[:emailok] = 1
    redirect_to lsd_lifeprofiles_path+"/show"

  end #end lifeprofile
  
  #GET /lsd_emailer/new/decisionsummary
  def decisionsummary
    recipient = Array.new
    emails_temp = params[:email][:to].split(",")
    for i in 0 .. emails_temp.size-1 do
        recipient.push(emails_temp[i].to_s)  #["bill@microsoft.com", "steve@apple.com"]
    end
    
    params[:email][:subject] = session[:user_publicname] +" #{t 'section.Summary_Analytics.txt_title_send_email_subject'}"
    params[:email][:from] = (t 'Emailer.email_from_name') + "<no-reply@letsimondecide.com>"
    tie_text = (t 'section.My_Decisions.txt_upps_tie')
    LsdEmailer.deliver_decisionsummary(recipient, params[:email], session[:user_decision], session[:user_id], session[:user_publicname], session[:locale], tie_text, (t 'date.month_names'), (t 'Emailer.simonURL'), LsdUser.find(session[:user_id], :select=>["login"]).login)
    
    flash[:emailok] = 1
    redirect_to lsd_decisions_path+"/show/decisionsummary"

  end #end decisionsummary

  def decisionactionplan     
    recipient = Array.new
    emails_temp = params[:email][:to].split(",")
    for i in 0 .. emails_temp.size-1 do
        recipient.push(emails_temp[i].to_s)  #["bill@microsoft.com", "steve@apple.com"]
    end
    params[:email][:subject] = session[:user_publicname] +" #{t 'section.Action_Plan.txt_title_send_email_subject'}"
    params[:email][:from] = (t 'Emailer.email_from_name') + "<no-reply@letsimondecide.com>"
    LsdEmailer.deliver_decisionactionplan(recipient, params[:email], session[:user_decision], session[:locale], (t 'date.month_names'), (t 'section.My_Decisions.txt_upps_tie'), LsdUser.find(session[:user_id], :select=>["login"]).login)
    
    flash[:emailok] = 1
    redirect_to edit_lsd_decisionactionplan_path(session[:user_decision])
 
  end #end decisionsummary
  
  #simon questionnaire
  def sendquestionnaire    
    LsdEmailer.deliver_sendquestionnaire(params, session[:user_publicname], session[:user_login])
    render :text => "1"
  end #end sendquestionnaire
  
  #simon footer email
  def sendgemail

    if !session[:user_id].nil?
      verifyuser

      recipient = Array.new
      emails_temp = params[:emailto].split(",")
      for i in 0 .. emails_temp.size-1 do
          recipient.push(emails_temp[i].to_s)  #["bill@microsoft.com", "steve@apple.com"]
      end
      LsdEmailer.deliver_sendgemail(recipient, params[:message], session[:user_publicname], session[:user_login], (t "bottombar.txt_generic_email_subject"), session[:locale])
      render :text => "1"
      #puts ""+session[:user_id].to_s+" usuario autenticado"
    else

      recipient = Array.new
      emails_temp = params[:emailto].split(",")
      for i in 0 .. emails_temp.size-1 do
          recipient.push(emails_temp[i].to_s)  #["bill@microsoft.com", "steve@apple.com"]
      end
      LsdEmailer.deliver_sendgemail(recipient, params[:message], params[:gemailname], params[:gemailfrom], (t "bottombar.txt_generic_email_subject"), I18n.locale)
      render :text => "1"
    end
    #recipient = Array.new
    #emails_temp = params[:emailto].split(",")
    #for i in 0 .. emails_temp.size-1 do
    #    recipient.push(emails_temp[i].to_s)  #["bill@microsoft.com", "steve@apple.com"]
    #end
    #LsdEmailer.deliver_sendgemail(recipient, params[:message], session[:user_publicname], session[:user_login], (t "bottombar.txt_generic_email_subject"))
    #render :text => "1"
  end #end sendquestionnaire

  
  #---------------------------------------------------------------------------------------------------------------------------    
  #private
  #verify if the user session exist. If nor go to home
  #def verifyuser
  #  check = LsdUser.checkSession(session[:user_id], (t 'Emailer.simonURL'))
  #  if( check == 0)
  #    ""
  #  else
  #    flash[:checksession]=1
  #    redirect_to (check)
  #  end
  #end #end controller

end
