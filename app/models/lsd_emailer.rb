class LsdEmailer < ActionMailer::Base  
  
  #@subject defines the e-mail subject.
  #@body is a Ruby hash that contains values with which you can populate the mail template. You created three key-value pairs: title, email, and message
  #@recipients is a list of the people to whom the message is being sent.
  #@from defines who the e-mail is from.
  #@sent_on takes the sent_at parameter and sets the timestamp of the e-mail.
  #@headers is another hash that enables you to modify the e-mail headers. For example, you can set the MIME type of the e-mail if you want to send either plain text or HTML e-mail.
  
# ---------------------------------------------------------------
#emails sended to users
# ---------------------------------------------------------------  
  #recommend to others. lsd_emailer_controller recive the request
  def recommendOthers(recipient, subject, message, email_title, locale, username, from, sent_at = Time.now)
      @message = message
      @email_title = email_title
      @locale = locale
      @username = username
      @action="recommend"
      
      @subject = username + ", " + subject
      @bcc = recipient
      @from = from + "<no-reply@letsimondecide.com>"      
      @sent_on = sent_at
      @body = Hash.new
      @headers = {}
      
      @template_title = "Olvidaste tu Contraseña??"
      
   end
  
  #Welcome automatic email
  def welcome(recipient, recipient_login, recipient_pswd, activation_code, subject_txt, locale, from, sent_at = Time.now)
    @recipient_login = recipient_login
    @recipient_pswd = recipient_pswd    
    @recipient_activation_code = activation_code
    
    @subject = subject_txt 
    @email_title = @subject
    @locale = locale
    
    @recipients = recipient
    @from = from+"<no-reply@letsimondecide.com>"    
    @sent_on = sent_at
    @body = Hash.new
    @headers['Reply-To']="support@letsimondecide.com"
      
    @template_title = "Bienvenido a Let Simon Decide"
  end
  
  def newusernotification(user_email, sent_at = Time.now)
    @user_email=user_email
    @recipients = 'support@letsimondecide.com'
    @subject = "LSD Nuevo Usuario se registró"
    @sent_on = sent_at
    @body = Hash.new
    @headers = {}
  end
  
  #send new password
  def forgotpassword(recipient, recipient_login, recipient_pswd, subject_txt, locale, from, sent_at = Time.now)
    @recipient_login = recipient_login
    @recipient_pswd = recipient_pswd    
    
    @subject = subject_txt 
    @email_title = @subject    
    @locale = locale
    
    @recipients = recipient
    @from = from + "<support@letsimondecide.com>"
    @sent_on = sent_at
    @body = Hash.new
    @headers = {}
      
    @template_title = "Bienvenido a Let Simon Decide"
  end
   
# ---------------------------------------------------------------
#emails sended to support@letsimondecide.com
# ---------------------------------------------------------------
  
  #sendquestionnaire. lsd_emailer_controller recive the request
  def sendquestionnaire(message, username, useremail, sent_at = Time.now)
      @message = message
      @useremail = useremail
      @username = username
      
      @subject = "SIMON Questionnaire: Your thoughts?" 
      @recipients = 'simon@letsimondecide.com'
      @from = "Let Simon Decide<no-reply@letsimondecide.com>"      
      @sent_on = sent_at
      @body = Hash.new
      @headers = {}
      
      @template_title = "Olvidaste tu Contraseña??"
      
   end
  
  #send a suggest for new decision topic
  def suggestdecision(decisionname, decisionobjective, useremail, flag, subject_txt, locale, sent_at = Time.now)
    @decisionname = decisionname
    @decisionobjective = decisionobjective    
    
    @subject = subject_txt 
    @email_title = @subject
    @locale = locale
    @useremail = useremail
    @flag = flag=="0" ? "Usuario no registrado":"Usuario registrado"
    
    @recipients = 'support@letsimondecide.com'
    @from = 'no-reply@letsimondecide.com'
    @sent_on = sent_at
    @body = Hash.new
    @headers = {}
      
    @template_title = ""
    
  end
  
  #send a suggest for new decision topic
  def contactus(username, useremail, msgsubject, message, subject_txt, locale, sent_at = Time.now)
    @username = username
    @useremail = useremail    
    @email_title = msgsubject
    @message = message
    @locale = locale
    
    @subject = subject_txt
    @recipients = 'support@letsimondecide.com'
    @from = 'no-reply@letsimondecide.com'
    @sent_on = sent_at
    @body = Hash.new
    @headers = {}
      
    @template_title = ""
    
  end
  
  #send a suggest for new decision topic
  def reportabuse(user, msgsubject, message, sent_at = Time.now)
    @username = user    
    @message = message
    
    @subject = msgsubject
    @recipients = 'support@letsimondecide.com'
    @from = 'no-reply@letsimondecide.com'
    @bcc = "margaret@ayaxsystems.com"
    @sent_on = sent_at
    @body = Hash.new
    @headers = {}
      
    @template_title = ""
    
  end
  

# ---------------------------------------------------------------
#emails sended to selected users
# ---------------------------------------------------------------
  #send the user life profile
  def lifeprofile(recipient, message_params, user_id, locale, username, replyto, sent_at = Time.now)
    
    @user_id = user_id
    @user_public_name = username
    @help = "lifeprofile_summary"
        
    @g = LsdGoal.getresumerecord(user_id)
    @cs = LsdCurrentsituation.getresumerecord(user_id)
    @pt = LsdPersonalitytype.getresumerecord(user_id)
    @fa = LsdFavoriteactivity.getresumerecord(user_id)
    @ds = LsdDecisionstyle.getresumerecord(user_id) 
    
    @fromdecisionsummary=1
    @user_message = message_params[:fkmsg]
    @locale = locale
    
    @actualPersonality_dominant = @pt.pt_dominanttype
    @actualPersonality_alternative = @pt.pt_alternativetype
    @typedetails = {}
    @typedetails["chk_monkey"] = ["hlp_monkey_imaginative", "hlp_monkey_creative", "hlp_monkey_crafter", "hlp_monkey_performer", "hlp_monkey_composer", "hlp_monkey_independent", "hlp_monkey_inventive", "hlp_monkey_intuitive", "hlp_monkey_inspired", "hlp_monkey_productive"]
    @typedetails["chk_squirrel"] = ["hlp_squirrel_careful", "hlp_squirrel_controlled", "hlp_squirrel_conscientious", "hlp_squirrel_disciplined", "hlp_squirrel_pragmatic", "hlp_squirrel_orderly", "hlp_squirrel_cautious", "hlp_squirrel_structured", "hlp_squirrel_reliable", "hlp_squirrel_perfectionist"]
    @typedetails["chk_elephant"] = ["hlp_elephant_analytical", "hlp_elephant_methodical", "hlp_elephant_practical", "hlp_elephant_scientific", "hlp_elephant_inventor", "hlp_elephant_critical_thinker", "hlp_elephant_rational", "hlp_elephant_logical", "hlp_elephant_calculating", "hlp_elephant_consistent"]
    @typedetails["chk_lion"] = ["hlp_lion_gregarious", "hlp_lion_impulsive", "hlp_lion_competitive", "hlp_lion_assertive", "hlp_lion_shrewd", "hlp_lion_outgoing", "hlp_lion_ambitious", "hlp_lion_sociable", "hlp_lion_communicative", "hlp_lion_dominant"]
    @typedetails["chk_bear"] = ["hlp_bear_respectful", "hlp_bear_selfdirected", "hlp_bear_private", "hlp_bear_stoic", "hlp_bear_solitary", "hlp_bear_thoughtful", "hlp_bear_dependable", "hlp_bear_cooperative", "hlp_bear_solicitous", "hlp_bear_conventional"]
    @typedetails["chk_giraffe"] = ["hlp_giraffe_pleasure_seeking", "hlp_giraffe_flexible", "hlp_giraffe_adventurous", "hlp_giraffe_nonconforming", "hlp_giraffe_friendly", "hlp_giraffe_impetuous", "hlp_giraffe_impulsive", "hlp_giraffe_casual", "hlp_giraffe_unconcerned", "hlp_giraffe_relaxed"]
    
    @subject = message_params[:subject]
    @recipients = replyto
    @bcc = recipient
    @from = message_params[:from] 
    @sent_on = sent_at
    @body = Hash.new
    @headers['Reply-To']="#{replyto}"
   
  end

  #send the decisoin summary
  def decisionsummary(recipient, message_params, decision, user_id, login, locale, tie_text, months, url_images, replyto, sent_at = Time.now)
    
    @lsd_decision = LsdDecision.decisionresume(decision)
    @alternatives = LsdDecisionalternative.listAll(decision)
    @factors = LsdDecisionfactor.listAll(decision)
    @lsd_personality = LsdPersonalitytype.getresumerecord(user_id)
    @lsd_decisionstyle = LsdDecisionstyle.getdecisionstyle(user_id)
        
    @user_login = login
    @decisionId = decision          
    @simonBubbleSays = "summary_analytics"
    
    temp = @lsd_decision.d_creationdate.to_s(:db).split(" ")
    temp2 = temp[0].split("-")
    monthtemp = months
    
    if(locale.to_s=="en-US")
      @decisionCreateDate = monthtemp[temp2[1].to_i].to_s+" "+temp2[2].to_s+"th - "+temp2[0].to_s
    else
      @decisionCreateDate = monthtemp[temp2[1].to_i].to_s+" "+temp2[2].to_s+" - "+temp2[0].to_s
    end
        
    @total = Hash.new
    @name = Hash.new
    @factorsSort = Hash.new
    @name_factor = Hash.new
    @importance_factor = Hash.new
    @factorsScore = Hash.new
    @lifematch = Hash.new
    @pointsofView = Hash.new
    #do alternatives hash table
    for alternative in @alternatives do
      @total["#{alternative.id}"] = 0
      @name["#{alternative.id}"] = alternative.da_name
    end
        
    #do factors hash table / for score factors graph
      actualfactors = Array.new #contains the factor id list
      i=0
      for factor in @factors do
        @factorsSort["#{factor.id}"] = 0
        @name_factor["#{factor.id}"] = factor.df_name
        @importance_factor["#{factor.id}"] = factor.df_importance
        actualfactors[i] = factor.id
        i = i+1
      end
        
    @bestalternative = @lsd_decision.d_bestoption > 0 ? @name["#{@lsd_decision.d_bestoption}"] : "<span class=\"bold\">"+tie_text+"</span>"
    #available tools
    @tools = @lsd_decision.d_selectedtools_text.split "," 

    LsdDecision.retrieveTotals(@total, @factorsSort, actualfactors, @importance_factor, @factorsScore, @lifematch, @pointsofView, @name, @decisionId, @tools)
    
    #sort all scores
    @min_to_max = @total.sort_by {|k,v| v} #sort the hash min to max
    
    #best option higher than the next best option
    @percentaje= @min_to_max[@min_to_max.size-1][1]==0 ? 0 : @min_to_max[@min_to_max.size-2][1]==0 ? 100 : (((@min_to_max[@min_to_max.size-1][1].to_f/@min_to_max[@min_to_max.size-2][1].to_f)-1.to_f)*100.to_f).round
    #for relative percentage bar graph
    @dividedby = @min_to_max[@min_to_max.size-1][1]==0 ? 1 : @min_to_max[@min_to_max.size-1][1]      
    @max_bar_size = 80
    @max_bar_size_new = @min_to_max[@min_to_max.size-1][1]>80 ? @max_bar_size : @min_to_max[@min_to_max.size-1][1] 
    
    #calculate score totals for summary
    @total_scores=Array.new(3,0)
    @star_scores=Array.new    
    if @tools.include?("chk_selectedtools_myscores") && (@factorsSort.size>0 && @factorsScore.size>0) 
      LsdDecision.calculateSummaryScores(@total_scores,@star_scores,@min_to_max,@factorsScore,@factorsSort,url_images)
    end    
    #calculate life match totals for summary
    @total_life=Array.new(3,0)
    @star_life=Array.new
    if @tools.include?("chk_selectedtools_mylifematch") 
      LsdDecision.calculateSummaryLifeMatch(@total_life,@star_life,@min_to_max,@lifematch,url_images)
    end
    #calculate points of view totals for summary
    @total_points=Array.new(3,0)
    @star_points=Array.new
    if @tools.include?("chk_selectedtools_mypointsofview") 
      LsdDecision.calculateSummaryPointsofView(@total_points,@star_points,@min_to_max,@pointsofView,url_images)
    end
       
    #verify if life profile has data for using the life match tool
    @hidden_tools = Hash.new
    LsdDecision.hidetools(decision, @hidden_tools)    
    
    @selected_summary_analytics = 1
    
    #for lef menu navigation
    @decision_profile = lsd_decisions_path+"/#{decision}/edit"                
        
    @breadcrumb = ""
        
    @fromdecisionsummary=1
    @user_message = message_params[:fkmsg]
    @locale = locale
    
    @subject = message_params[:subject]
   # @recipients = replyto
    @bcc = recipient
    @from = message_params[:from] 
    @sent_on = sent_at
    @body = Hash.new
    @headers['Reply-To']="#{replyto}"
       
  end
  
  #send the action plan
  def decisionactionplan(recipient, message_params, decision, locale, month_names, txt_tie, replyto, sent_at = Time.now)
    
    @lsd_decisionactionplans = LsdDecisionactionplan.find(:first, :conditions=>["lsd_decisions_id=#{decision}"])
    @lsd_decisionInfo = LsdDecision.getForActionPlan(decision)       
    
    @bestalternative = @lsd_decisionInfo.d_bestoption == -1 ? "<span class=\"bold\">"+txt_tie+"</span>" : @lsd_decisionInfo.da_name
    
    #date print format
    temp =  @lsd_decisionInfo.d_creationdate.to_s(:db).split(" ")
    temp2 = temp[0].split("-")
    monthtemp = month_names
    if(locale.to_s=="en-US")
      @decisionCreateDate = monthtemp[temp2[1].to_i].to_s+" "+temp2[2].to_s+"th - "+temp2[0].to_s
    else
      @decisionCreateDate = monthtemp[temp2[1].to_i].to_s+" "+temp2[2].to_s+" - "+temp2[0].to_s
    end
    
    #marshal de-serialization
    @all_what = LsdDecisionactionplan.deserialize(@lsd_decisionactionplans.ap_what)
    @all_when = LsdDecisionactionplan.deserialize(@lsd_decisionactionplans.ap_when)
    @all_who = LsdDecisionactionplan.deserialize(@lsd_decisionactionplans.ap_who)    
    @all_status = LsdDecisionactionplan.deserialize(@lsd_decisionactionplans.ap_status)    

    @fromdecisionsummary=1
    @user_message = message_params[:message]
    @locale = locale
    
    @subject = message_params[:subject]
   # @recipients = replyto
    @bcc = recipient
    @from = message_params[:from]  #'no-reply@letsimondecide.com'
    @sent_on = sent_at
    @body = Hash.new
    @headers['Reply-To']="#{replyto}"
       
  end
  
    #sendquestionnaire. lsd_emailer_controller recive the request
  def sendgemail(recipient, message, username, useremail, subject, locale, sent_at = Time.now)
      @bcc = recipient
      @message = message            

      @locale = locale

      @subject = username+" "+subject 
      @recipients = 'simon@letsimondecide.com'
      @from = "Let Simon Decide<no-reply@letsimondecide.com>"      
      @sent_on = sent_at
      @body = Hash.new
      @headers['Reply-To']="#{useremail}"
      
      @template_title = ""
      
   end
  
  def sendchangepassword(recipient, recipient_login, recipient_pswd, subject_txt, locale, sent_at = Time.now)
    @recipient_login = recipient_login
    @recipient_pswd = recipient_pswd
    #@recipient_activation_code = activation_code

    @subject = subject_txt
    @email_title = @subject
    @locale = locale

    @recipients = recipient
    @from = "<no-reply@letsimondecide.com>"
    @sent_on = sent_at
    @body = Hash.new
    @headers['Reply-To']="support@letsimondecide.com"

    @template_title = ""
    if(@locale.to_s=="en-US")
      @template_title = "Change Password in Let Simon Decide"
    else
      @template_title = "Cambio de Password en Let Simon Decide"
    end
  end

  def sendcommentaboutyourdecision(recipient, recipient_login, subject_txt, locale, name, login, message, name_decision, id_decision, sent_at = Time.now)

    #quien lo envia
    @name = name
    @login = login
    @message = message

    @locale = locale
    @head_mess = ""
    if(@locale.to_s=="en-US")
      @head_mess = "Comment:"
    else
      @head_mess = "Comentario:"
    end
    #end

    #quien lo recibe
    @name_decision = name_decision
    @id_decision = id_decision
    @recipient_login = recipient_login

    @subject = subject_txt
    @email_title = @subject

    @recipients = recipient
    @from = "<no-reply@letsimondecide.com>"
    @sent_on = sent_at
    @body = Hash.new
    @headers['Reply-To']="support@letsimondecide.com"
  end

  def replyownercomment(recipient, subject_txt, name_decision, id_decision, locale, sent_at = Time.now)

    #quien lo envia
    @locale = locale
    #end

    #quien lo recibe
    @name_decision = name_decision
    @id_decision = id_decision

    @subject = subject_txt
    @email_title = @subject

    @recipients = recipient
    @from = "<no-reply@letsimondecide.com>"
    @sent_on = sent_at
    @body = Hash.new
    @headers['Reply-To']="support@letsimondecide.com"
  end

  def reportabusecomment(public_name, user_login, decision_id, dc_name, dc_email, comment, sent_at = Time.now)

    #contenido email
    @public_name = public_name
    @user_login = user_login
    @decision_id = decision_id
    @dc_name = dc_name
    @dc_email = dc_email
    @comment = comment


    @recipients = "support@letsimondecide.com"
    @from = "<no-reply@letsimondecide.com>"
    @sent_on = sent_at
    @body = Hash.new
  end

end
