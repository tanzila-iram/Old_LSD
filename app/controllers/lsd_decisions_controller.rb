class LsdDecisionsController < ApplicationController
  before_filter :verifyuser, :except => [:show, :likedecision]

  #agregado jucachap
  protect_from_forgery :except => [:create, :destroy, :update]
  #end.jucachap
  
  # GET /lsd_decisions
  # GET /lsd_decisions.xml
  # presents the decision list: MY DECISIONS
  def index

      #new jucachap
      if params[:sid].nil?
      #end jucachap

        orderby = (!params[:orderby].nil? && params[:orderby].strip!="" && (params[:orderby]=="name" || params[:orderby]=="outcome")) ? params[:orderby] : "completedate"
        @lsd_decisions = LsdDecision.userDecisions(session[:user_id], orderby)

        #new jucachap
        @comments_decision = Array.new(@lsd_decisions.size)
        @likes_decision = Array.new(@lsd_decisions.size)
        for lsd_decision in @lsd_decisions do
          @comments_decision[lsd_decision.id] = LsdDecisioncomment.find(:first, :select => ["count(id) as total"], :conditions => ["lsd_decisions_id = ?", lsd_decision.id])
          @likes_decision[lsd_decision.id] = LsdDecisionlike.find(:first, :select => ["count(id) as total"], :conditions => ["lsd_decisions_id = ?", lsd_decision.id])
        end
        #end.jucachap

        session[:user_decisionNavigation] =  Array.new(17)
        session[:user_decisionNewTools] = Array.new(3)
        session[:factorflag]=0 #1: summary enable

        @user_login = session[:user_login].to_s
        @user_public_name = session[:user_publicname]
        @param=params

        @g = LsdGoal.countrecords(session[:user_id])
        @cs = LsdCurrentsituation.countrecords(session[:user_id])
        @pt = LsdPersonalitytype.getresumerecord(session[:user_id])
        @fa = LsdFavoriteactivity.countrecords(session[:user_id])
        @ds = LsdDecisionstyle.getresumerecord(session[:user_id])
        @locale = session[:locale]
        @tips = LsdSimontip.listAll(@locale)

        @hidden_tools = Hash.new
        @hidden_tools["hide_scores"] = 0
        @hidden_tools["hide_lifematch"] = 0
        @hidden_tools["hide_pointofview"] = 0

        @simonBubbleSays="mydecisions"
        @breadcrumb="<a href=\"#\"> #{t 'Breadcrumbs.my_decisions'}</a>"

        @recommendOk = flash[:emailok].nil? ? 0 : 1
        @resetScoreFactors = flash[:reviewscorefactors].nil? ? 0 : 1

        #identifier if facebook connect exists
        @lsd_user = LsdUser.find(session[:user_id])
        @put_button_link_accounts = (@lsd_user.facebook_user_id.nil? || @lsd_user.facebook_user_id.to_s == "" ? true : false)

      #new jucachap, formato json my decisions
      else
        
        @lsd_decisions = LsdDecision.userDecisions_ws(params[:sid])

        #if !params[:locale].nil? && (params[:locale] == "en-US" || params[:locale] == "es-MX") && !params[:disp].nil? && !params[:key].nil?
        @json_result = ""
        for lsd_decision in @lsd_decisions
          @json_result += "{ \"id\" : \"#{lsd_decision[:id]}\", \"creationdate\" : \"#{lsd_decision[:d_completedate].to_s(:db)[0, lsd_decision[:d_completedate].to_s(:db).length-9]}\", \"check_id\" : \"#{lsd_decision[:lsd_checklist_id]}\", \"name\" : \"" + lsd_decision[:d_name] + "\", \"comeback\" : \"#{lsd_decision[:d_seccioncomeback]}\"}, "
        end

        if @lsd_decisions.empty? || (params[:disp].nil? || params[:disp] != "iphone")
          #@json_result = "{\"result\" : [{ \"status\" : \"500\"}]}" #+ @tempo
          @json_result = "{ \"result\" : \"\", \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\", \"status\" : \"200\", \"code\" : \"6\" }"
        else
          @json_result = "{ \"result\" : [ #{@json_result[0, @json_result.length-2]} ], \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\", \"status\" : \"200\" }"
        end
        
      end
      #end.jucachap
      
      respond_to do |format|
        format.html # index.html.erb
        format.json { render :text => @json_result }#@lsd_decisions.to_json }
      end    
  end
         
  # GET /lsd_decisions/1
  # GET /lsd_decisions/1.xml
  def show
    #si la decision no existe redireccionar a HelpOthers, jucachap
    if !LsdDecision.exists?(params[:decision_id].to_i)
      redirect_to "/pages/helpothers"
    else
      @lsd_decision = LsdDecision.decisionresume(params[:decision_id])
      if((@lsd_decision.nil? || @lsd_decision.d_public!=1) && params[:preview].nil?)
        redirect_to "/pages/helpothers"
      else
        @hide_templateHeader = 0
        if(!params[:preview].nil? && params[:preview]=="1")
          @hide_templateHeader = 1
        end
        
        @showmydecisionstab = session[:user_login].nil? ? 0 : 1
        @decisionId = params[:decision_id]
        @alternatives = LsdDecisionalternative.listAll(@decisionId)
        @factors = LsdDecisionfactor.listAll(@decisionId)
        @lsd_personality = LsdPersonalitytype.getresumerecord(@lsd_decision.lsd_users_id)
        @lsd_decisionstyle = LsdDecisionstyle.getdecisionstyle(@lsd_decision.lsd_users_id)
        @max_bar_size = 80
            
        @user_login = session[:user_login].nil? ? "" : session[:user_login]
        @simonBubbleSays = "summary_analytics"
        @breadcrumb="<a href=\"/pages/helpothers\"> #{t 'Breadcrumbs.page_helpothers'}</a><img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /><a href=\"#\"> #{t 'Breadcrumbs.decision_summary'}</a>"
        
        @page_title = "Let Simon Decide - #{@lsd_decision.d_name}"
        
        temp = @lsd_decision.d_creationdate.to_s(:db).split(" ")
        temp2 = temp[0].split("-")
        monthtemp = (t 'date.month_names')
        
        if(session[:locale].to_s=="en-US")
           case temp2[2].to_s
             when "01" then  dateday="st"
             when "02" then  dateday="nd"
             when "03" then  dateday="rd"
             else
                dateday="th"
          end  
          @decisionCreateDate = monthtemp[temp2[1].to_i].to_s+" "+temp2[2].to_s+"#{dateday} - "+temp2[0].to_s
        else
          @decisionCreateDate = monthtemp[temp2[1].to_i].to_s+" "+temp2[2].to_s+" - "+temp2[0].to_s
        end
        
        @decision_user = LsdUserprofile.getuserpublicname(@lsd_decision.lsd_users_id)
            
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
        
        #available tools
        @tools = @lsd_decision.d_selectedtools_text.split ","           
        #best option higher than the next best option
        @bestalternative = @lsd_decision.d_bestoption > 0 ? @name["#{@lsd_decision.d_bestoption}"] : "<span class=\"bold\">"+(t 'section.My_Decisions.txt_upps_tie')+"</span>"
    
        LsdDecision.retrieveTotals(@total, @factorsSort, actualfactors, @importance_factor, @factorsScore, @lifematch, @pointsofView, @name, @decisionId, @tools)        
        
        #sort all scores
        @min_to_max = @total.sort_by {|k,v| v} #sort the hash min to max                  
        @percentaje= @min_to_max[@min_to_max.size-1][1]==0 ? 0:@min_to_max[@min_to_max.size-2][1]==0 ? 100:(((@min_to_max[@min_to_max.size-1][1].to_f/@min_to_max[@min_to_max.size-2][1].to_f)-1.to_f)*100.to_f).round
        #for relative percentage bar graph
        @dividedby = @min_to_max[@min_to_max.size-1][1]==0 ? 1:@min_to_max[@min_to_max.size-1][1]      
        @max_bar_size_new = @min_to_max[@min_to_max.size-1][1]>80 ? @max_bar_size : @min_to_max[@min_to_max.size-1][1] 
        
        #calculate score totals for summary
        @total_scores=Array.new(3,0)
        @star_scores=Array.new    
        if @tools.include?("chk_selectedtools_myscores") && (@factorsSort.size>0 && @factorsScore.size>0) 
          LsdDecision.calculateSummaryScores(@total_scores,@star_scores,@min_to_max,@factorsScore,@factorsSort,"/")
        end    
        #calculate life match totals for summary
        @total_life=Array.new(3,0)
        @star_life=Array.new
        if @tools.include?("chk_selectedtools_mylifematch") 
          LsdDecision.calculateSummaryLifeMatch(@total_life,@star_life,@min_to_max,@lifematch,"/")
        end
        #calculate points of view totals for summary
        @total_points=Array.new(3,0)
        @star_points=Array.new
        if @tools.include?("chk_selectedtools_mypointsofview") 
          LsdDecision.calculateSummaryPointsofView(@total_points,@star_points,@min_to_max,@pointsofView,"/")
        end
        
        if session[:locale].nil?
          session[:locale]=I18n.locale 
        end
    
        # -----------  LEFT MENU IS NOT VISIBLE BUT DO NOT DELETE ---------------
        #verify if life profile has data for using the life match tool
        @hidden_tools = Hash.new
        LsdDecision.hidetools(params[:decision_id], @hidden_tools)      
        @selected_summary_analytics = 1            
        
        if(session[:user_decisionNavigation].nil?)
            session[:user_decisionNavigation]=Array.new
        end
        if(session[:user_decisionNewTools])
            session[:user_decisionNewTools] = Array.new(3)
        end
               
        if !@lsd_personality.nil?
          typedetails = {}
          typedetails["chk_monkey"] = ["hlp_monkey_imaginative", "hlp_monkey_creative", "hlp_monkey_crafter", "hlp_monkey_performer", "hlp_monkey_composer", "hlp_monkey_independent", "hlp_monkey_inventive", "hlp_monkey_intuitive", "hlp_monkey_inspired", "hlp_monkey_productive"]
          typedetails["chk_squirrel"] = ["hlp_squirrel_careful", "hlp_squirrel_controlled", "hlp_squirrel_conscientious", "hlp_squirrel_disciplined", "hlp_squirrel_pragmatic", "hlp_squirrel_orderly", "hlp_squirrel_cautious", "hlp_squirrel_structured", "hlp_squirrel_reliable", "hlp_squirrel_perfectionist"]
          typedetails["chk_elephant"] = ["hlp_elephant_analytical", "hlp_elephant_methodical", "hlp_elephant_practical", "hlp_elephant_scientific", "hlp_elephant_inventor", "hlp_elephant_critical_thinker", "hlp_elephant_rational", "hlp_elephant_logical", "hlp_elephant_calculating", "hlp_elephant_consistent"]
          typedetails["chk_lion"] = ["hlp_lion_gregarious", "hlp_lion_impulsive", "hlp_lion_competitive", "hlp_lion_assertive", "hlp_lion_shrewd", "hlp_lion_outgoing", "hlp_lion_ambitious", "hlp_lion_sociable", "hlp_lion_communicative", "hlp_lion_dominant"]
          typedetails["chk_bear"] = ["hlp_bear_respectful", "hlp_bear_selfdirected", "hlp_bear_private", "hlp_bear_stoic", "hlp_bear_solitary", "hlp_bear_thoughtful", "hlp_bear_dependable", "hlp_bear_cooperative", "hlp_bear_solicitous", "hlp_bear_conventional"]
          typedetails["chk_giraffe"] = ["hlp_giraffe_pleasure_seeking", "hlp_giraffe_flexible", "hlp_giraffe_adventurous", "hlp_giraffe_nonconforming", "hlp_giraffe_friendly", "hlp_giraffe_impetuous", "hlp_giraffe_impulsive", "hlp_giraffe_casual", "hlp_giraffe_unconcerned", "hlp_giraffe_relaxed"]
  
          @title_domiant = ""
          @title_alternative = ""
          typedetails.each do |key,value|
            if(key == @lsd_personality.pt_dominanttype.to_s)
              value.each do |typedetail|
               @title_domiant += (t "section.Personality.#{typedetail}")+"<br />"
              end #end value.each
            end #end if
            if(key == @lsd_personality.pt_alternativetype.to_s)
              value.each do |typedetail|
                @title_alternative += (t "section.Personality.#{typedetail}")+"<br />"
              end #end value.each
            end #end if
          end #end typedetails.each
        end #end if personality not nil
  
        #SECTION OF COMMENTS
        
        #ubicar aqui los mensajes relacionados a la decision actual
        @comments = false
        @total_comments = 0
        @lsd_decisioncomments = LsdDecisioncomment.find(:all, :conditions => ["lsd_decisions_id = ? and state = 'active'", params[:decision_id]], :order => "dc_creationdate DESC")#, :limit => 5)
        if !@lsd_decisioncomments.empty?
          @comments = true
          @total_comments = @lsd_decisioncomments.size
        end
  
        @likes_decision = LsdDecisionlike.find(:all, :select => "dl_like, count(dl_like) as total", :conditions => ["lsd_decisions_id = ?", params[:decision_id]], :group => "dl_like", :order => "dl_like ASC")
        @likes_decision_2 = Array.new(@likes_decision.size)
        for like_decision in @likes_decision do
          @likes_decision_2[like_decision.dl_like-1] = like_decision.total
        end
  
        @like_this_decision = 0
        if !session[:user_id].nil?
          var_tmp = LsdDecisionlike.find(:first, :select => "dl_like", :conditions => ["lsd_decisions_id = ? and lsd_users_id = ?", params[:decision_id], session[:user_id]])
          @like_this_decision = var_tmp.nil? ? 0 : var_tmp.dl_like.to_i
          #puts @like_this_decision.inspect
        end
  
        @hidden_buttons = false
        if !cookies[:local_like].nil?
          @pares_likes = cookies[:local_like].to_s.split('$')
          @pares_likes2 = Array.new(@pares_likes.size)
          i = 0
          for par_like in @pares_likes do
            @pares_likes2[i] = par_like.to_s.split('&')
            if @pares_likes2[i][0].to_s == @decisionId.to_s
              @hidden_buttons = true
              @like_selected = @pares_likes2[i][1].to_i
            end
            i += 1
          end
        end
  
        #para saber si el user is propietario de la decision
        @owner_this_decision = !(LsdDecision.find(:all, :conditions => ["lsd_users_id = ? and id = ?", session[:user_id], @decisionId]).empty?)
        #si se da click desde un email de notificacion de comentario realizado a una decision
        #se crea una cookie para que cuando el usuario se logee quede en la misma decision listo para responder (si lo desea).
        cookies[:tocommentsback] = "/show/#{params[:decision_id]}#subtitle" if (!params[:from].nil? && params[:from].to_s == "emailcomment" && session[:user_id].nil?)
      end #end check if decision is public
    end #review if decision exist
  end #end public summary
  
  # GET /lsd_decisions/show/recommendsimon
  def recommendsimon
      @user_login = session[:user_login]       
      @decisionId = session[:user_decision]
      
      @hidden_tools = Hash.new
      @hidden_tools["hide_scores"] = 0
      @hidden_tools["hide_lifematch"] = 0
      @hidden_tools["hide_pointofview"] = 0
      
      @jQuery = "new_lsd_emailer"
      @simonBubbleSays="recomends"
      
      @breadcrumb="<a href=\"#{lsd_decisions_path}\"> #{t 'Breadcrumbs.my_decisions'}</a> <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /> 
                   <a href=\"#\"> #{t 'Breadcrumbs.recommendsimon'}</a> <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /> "
  end
  
  # GET /lsd_decisions/show/activatedecision
  def activatedecision
      LsdLifeprofilehistory.updateHistory(session[:user_id], session[:user_decision], params)
      LsdDecision.openDecision(session[:user_decision])
      redirect_to lsd_decisions_path+"/"+session[:user_decision]+"/edit"    
  end

  # GET /lsd_decisions/show/decisiongoto
  def decisiongoto
    if(params[:d] && params[:n] && params[:cb])      
      session[:user_decision] =  params[:d]
      session[:user_decisionName] =  params[:n]
      session[:user_decisionLanguage] =  params[:dlang]
      
      sectioncreated_and_newtools = LsdDecision.decisionSectionCreated_and_newtools(session[:user_decision])
      session[:user_decisionNewTools] = sectioncreated_and_newtools['d_newselectedtool'].split(";") #retrieve new tools
      temp=sectioncreated_and_newtools['d_seccioncreated'].split(";") # retrieve seccion created
      #for is necesary for changing the secction number type
      for x in 0..(temp.size-1) do
        session[:user_decisionNavigation][x] = temp[x].to_i
      end               
      session[:user_decisionNewTools][0]=session[:user_decisionNewTools][0].to_i
      session[:user_decisionNewTools][1]=session[:user_decisionNewTools][1].to_i
      session[:user_decisionNewTools][2]=session[:user_decisionNewTools][2].to_i
      
      exterResources=LsdDecision.decisionChecklistExternResources(session[:user_decision])
      if !exterResources.nil?
        session[:user_decisionGrydz] = exterResources.grydz_script
      end
                         
        if(!params[:ap].nil?)      
          if(params[:ap] == "true" ) #action plan
            redirect_to params[:cb]
          else
            redirect_to params[:cb]+"/new"
          end        
        else                    
          if(params[:bd]=="true") #blocked decision
            if(params[:bo].to_i > 0) #(best_option) decision finished Navigate only by viewing information
                if(!params[:c].nil? && params[:c]=="1") #copy a blocked and finished decision
                  redirect_to duplicatedecision_complete(session[:user_decision], session[:user_decisionNavigation][3])
                else
                  redirect_to lsd_decisions_path+"/show/decisionsummary"
                end
            #reactivate the decision                    
            else
                if LsdDecision.verifyLifeMatch_data(session[:user_decision])==0
                  redirect_to lsd_decisions_path+"/show/activatedecision?foo=1"  #reactivate the decision              
                else 
                  redirect_to lsd_decisions_path+"/show/decisionprocess"
                end
            end #if a decision was taken
          else                 
              #review if the user need to fill the score factors and if the simonsays and summary is blocked
              if(params[:fflag]=="1")
                session[:factorflag]=1
                @lsd_decisionscorefactor = LsdDecisionscorefactor.listAll(session[:user_decision])                                                   
                redirect_to lsd_decisionscorefactors_path+"/"+@lsd_decisionscorefactor[0][:lsd_decisionalternatives_id].to_s+"/edit"
              else  
                if(!params[:c].nil? && params[:c]=="1")#copy the decision
                  redirect_to duplicatedecision_complete(session[:user_decision], session[:user_decisionNavigation][3])
                else
                  case params[:cb]
                    when "lsd_decisions" then redirect_to lsd_decisions_path+"/"+session[:user_decision]+"/edit"
                    when "lsd_decisionalternatives" then redirect_to lsd_decisionalternatives_path+"/"+session[:user_decision]+"/edit"
                    when "lsd_decisionfactors" then redirect_to lsd_decisionfactors_path+"/"+session[:user_decision]+"/edit"
                    when "lsd_decisionscorefactors" then @lsd_decisionscorefactor = LsdDecisionscorefactor.listAll(session[:user_decision])                                                   
                                                         redirect_to lsd_decisionscorefactors_path+"/"+@lsd_decisionscorefactor[0][:lsd_decisionalternatives_id].to_s+"/edit"
                    when "lsd_decisionmatchgoals" then @lsd_decisionmatchgoal = LsdDecisionmatchgoal.listAll(session[:user_decision])                                                 
                                                       redirect_to lsd_decisionmatchgoals_path+"/"+@lsd_decisionmatchgoal[0][:lsd_goals_id].to_s+"/edit"
                    when "lsd_decisionmatchsituations" then @lsd_decisionmatchsituation = LsdDecisionmatchsituation.listAll(session[:user_decision])                                                      
                                                            redirect_to lsd_decisionmatchsituations_path+"/"+@lsd_decisionmatchsituation[0][:lsd_currentsituations_id].to_s+"/edit"
                    when "lsd_decisionmatchpersonalities" then redirect_to lsd_decisionmatchpersonalities_path+"/"+session[:user_decision].to_s+"/edit"
                    when "lsd_decisionmatchactivities" then redirect_to lsd_decisionmatchactivities_path+"/"+session[:user_decision].to_s+"/edit"
                    when "lsd_decisionpointofviews" then redirect_to lsd_decisionpointofviews_path+"/"+session[:user_decision].to_s+"/edit"
                    else
                      redirect_to "/"+params[:cb]
                  end #end case
                end #end if copy the decision                
              end
          end #end if blocked
        end      
    else#no params
      redirect_to lsd_decisions_path
    end
  
  end
  
  # GET /lsd_decisions/show/yourprocess
  # GET /lsd_decisions/show/yourprocess.xml
  # DECISION PROCESS
  def decisionprocess
    @user_login = session[:user_login]
    @decisionName = session[:user_decisionName]
    @decisionId = session[:user_decision]
    
    @lsd_decision = LsdDecision.decisionresume(@decisionId)
    @alternatives = LsdDecisionalternative.listAll(@decisionId)
    @factors = LsdDecisionfactor.listAll(@decisionId)
    @lsd_personality = LsdPersonalitytype.getresumerecord(session[:user_id])
        
    @selected_decision_check = 1  #left menu selected link    
    @simonBubbleSays = "decision_process"
    
    temp = @lsd_decision.d_creationdate.to_s(:db).split(" ")
    temp2 = temp[0].split("-")
    monthtemp = (t 'date.month_names')
     
    if(session[:locale].to_s=="en-US")
      case temp2[2].to_s
           when "01" then  dateday="st"
           when "02" then  dateday="nd"
           when "03" then  dateday="rd"
           else
              dateday="th"
        end  
      @decisionCreateDate = monthtemp[temp2[1].to_i].to_s+" "+temp2[2].to_s+"#{dateday} - "+temp2[0].to_s
    else
      @decisionCreateDate = monthtemp[temp2[1].to_i].to_s+" "+temp2[2].to_s+" - "+temp2[0].to_s
    end
    
    #verify if life profile has data for using the life match tool
    @hidden_tools = Hash.new
    LsdDecision.hidetools(@decisionId, @hidden_tools)    
    
    if(@lsd_decision.d_blocked)
      @back_url = lsd_decisions_path
      @next_url = lsd_decisions_path
      @next_section = "My_Decisions.title_my_decisions"
      if(@lsd_decision.d_bestoption > 0) #decision already taken
        @next_section = "Summary_Analytics.title_summary"
        @next_url = lsd_decisions_path+"/show/decisionsummary"       
      end 
    else
      if(@hidden_tools["hide_scores"]==0) #factors score tool enabled
        @back_url = (session[:user_decisionNavigation][4]==1)? lsd_decisionfactors_path+"/new/importance" : new_lsd_decisionfactor_path
        @next_section = "Score_Factors.title_score_factors"
        if(LsdDecisionscorefactor.countrecords(@decisionId)>0)
          @lsd_decisionscorefactor = LsdDecisionscorefactor.listAll(@decisionId)
          @next_url = edit_lsd_decisionscorefactor_path(@lsd_decisionscorefactor[0][:lsd_decisionalternatives_id])
        else
          @next_url = new_lsd_decisionscorefactor_path
        end
      else #factors score tool disabled
        @back_url = new_lsd_decisionalternative_path
        if(@hidden_tools["hide_lifematch"]==0) #life match tool anabled
          @next_section = "Match_Goals.title_match_goals"
          if(LsdDecisionmatchgoal.countrecords(@decisionId)>0)
            @matchgoals = LsdDecisionmatchgoal.listAll(@decisionId)
            @next_url = edit_lsd_decisionmatchgoal_path(@matchgoals[0][:lsd_goals_id])
          else
            @next_url = new_lsd_decisionmatchgoal_path
          end
        else #life match tool disabled
          #the las option tool is points of view
          @next_section = "Match_Points_of_View.title_match_factspoints"
          if(LsdDecisionpointofview.countrecords(@decisionId)>0)
            @next_url = edit_lsd_decisionpointofview_path(@decisionId)
          else
            @next_url = new_lsd_decisionpointofview_path
          end  
        end
      end

	  #** added by lufeceba - 160609 **#
      if !@lsd_personality.nil?
        typedetails = {}
        typedetails["chk_monkey"] = ["hlp_monkey_imaginative", "hlp_monkey_creative", "hlp_monkey_crafter", "hlp_monkey_performer", "hlp_monkey_composer", "hlp_monkey_independent", "hlp_monkey_inventive", "hlp_monkey_intuitive", "hlp_monkey_inspired", "hlp_monkey_productive"]
        typedetails["chk_squirrel"] = ["hlp_squirrel_careful", "hlp_squirrel_controlled", "hlp_squirrel_conscientious", "hlp_squirrel_disciplined", "hlp_squirrel_pragmatic", "hlp_squirrel_orderly", "hlp_squirrel_cautious", "hlp_squirrel_structured", "hlp_squirrel_reliable", "hlp_squirrel_perfectionist"]
        typedetails["chk_elephant"] = ["hlp_elephant_analytical", "hlp_elephant_methodical", "hlp_elephant_practical", "hlp_elephant_scientific", "hlp_elephant_inventor", "hlp_elephant_critical_thinker", "hlp_elephant_rational", "hlp_elephant_logical", "hlp_elephant_calculating", "hlp_elephant_consistent"]
        typedetails["chk_lion"] = ["hlp_lion_gregarious", "hlp_lion_impulsive", "hlp_lion_competitive", "hlp_lion_assertive", "hlp_lion_shrewd", "hlp_lion_outgoing", "hlp_lion_ambitious", "hlp_lion_sociable", "hlp_lion_communicative", "hlp_lion_dominant"]
        typedetails["chk_bear"] = ["hlp_bear_respectful", "hlp_bear_selfdirected", "hlp_bear_private", "hlp_bear_stoic", "hlp_bear_solitary", "hlp_bear_thoughtful", "hlp_bear_dependable", "hlp_bear_cooperative", "hlp_bear_solicitous", "hlp_bear_conventional"]
        typedetails["chk_giraffe"] = ["hlp_giraffe_pleasure_seeking", "hlp_giraffe_flexible", "hlp_giraffe_adventurous", "hlp_giraffe_nonconforming", "hlp_giraffe_friendly", "hlp_giraffe_impetuous", "hlp_giraffe_impulsive", "hlp_giraffe_casual", "hlp_giraffe_unconcerned", "hlp_giraffe_relaxed"]

        @title_domiant = ""
        @title_alternative = ""
        typedetails.each do |key,value|
          if(key == @lsd_personality.pt_dominanttype.to_s)
            value.each do |typedetail|
             @title_domiant += (t "section.Personality.#{typedetail}")+"<br />"
            end #end value.each
          end #end if
          if(key == @lsd_personality.pt_alternativetype.to_s)
            value.each do |typedetail|
              @title_alternative += (t "section.Personality.#{typedetail}")+"<br />"
            end #end value.each
          end #end if
        end #end typedetails.each
      end #end if personality not nil
    end
    
    @resetScoreFactors = flash[:reviewscorefactors].nil? ? 0 : 1
    
    @breadcrumb = "<a href=\""+lsd_decisions_path+"\"> #{t 'Breadcrumbs.my_decisions'}</a> <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /> 
    <a href=\""+edit_lsd_decision_path(session[:user_decision])+"\">#{t 'Breadcrumbs.decision_profile'} </a> <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /> 
    <a href=\""+lsd_decisions_path+"/new/tools\"> #{t 'Breadcrumbs.decision_tools'} </a> <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /> 
    <a href=\""+edit_lsd_decisionalternative_path(session[:user_decision])+"\">#{t 'Breadcrumbs.decision_alternatives'}</a> <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /> 
    <a href=\""+edit_lsd_decisionfactor_path(session[:user_decision])+"\">#{t 'Breadcrumbs.decision_factors'}</a> <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /> 
    <a href=\"#\">#{t 'Breadcrumbs.decision_check'}</a>"
    
    respond_to do |format|
      if (!params[:cb].nil? && params[:cb].to_s == "1")
        format.html { redirect_to lsd_decisions_path }
      else
        format.html # tools.html.erb
      end
    end  
  end
  
  #DECISION SYMON SUGGESTION
  def simonsays

    #new jucachap
    conexion_off = false
    if !params[:disp].nil? && params[:disp].strip != "" && params[:disp] == "iphone" #validacion correcta para parametros pasados por GET
      
      conexion_off = true
    end
    
    if conexion_off
      @decisionId = params[:dec_id]
      temp = false
    else
    #end jucachap
    
    @user_login = session[:user_login]
    @decisionName = session[:user_decisionName]
    @decisionId = session[:user_decision]
    @simonBubbleSays = "simon_says"

    temp = session[:user_decisionNewTools][0]==1 || session[:user_decisionNewTools][1]==1 || session[:user_decisionNewTools][2]==1

    #new jucachap
    end
    #end jucachap

    #if ( session[:user_decisionNewTools][0]==1 || session[:user_decisionNewTools][1]==1 || session[:user_decisionNewTools][2]==1 )
    if( temp )
        redirect_to edit_lsd_decision_path(@decisionId)
    else
      @decisionAlternatives = LsdDecisionalternative.listAll(@decisionId)    # for alternative name    
          
      total = Hash.new
      name = Hash.new
      importance_factor = Hash.new
      total_factor = Hash.new #this hash is not used here but it is necessary
      actualfactors = LsdDecisionfactor.listAll(@decisionId) #Array.new #this array is not used here but it is necessary
  
      for alternative in @decisionAlternatives do
         total["#{alternative.id}"] = 0
         name["#{alternative.id}"] = alternative.da_name
      end
  
      total_scores = Hash.new
      total_lifematch = Hash.new
      total_pointofview = Hash.new
      
      @lsd_decision = LsdDecision.decisionresume(@decisionId)    
      #available tools
      @tools = @lsd_decision.d_selectedtools_text.split "," 
          
      LsdDecision.retrieveTotals(total, total_factor, actualfactors, importance_factor, total_scores, total_lifematch, total_pointofview, name, @decisionId, @tools)
  
      @alternativebestOption = Hash.new
      
      LsdDecision.selectBestOption(total, @alternativebestOption)
      alternativeSelected = @alternativebestOption["alternativeSelected"] #@temp[@temp.size-1][0] #get the last sub array key
      @alternativeName = alternativeSelected > 0 ? name["#{alternativeSelected}"] : (t 'section.My_Decisions.txt_upps_tie')
      alternativesTie = alternativeSelected < 0 ? @alternativebestOption["alternativesTie"] : "foo"
      
      #update the decision best option
      LsdDecision.updateSelectedAlternative(@decisionId, alternativeSelected, alternativesTie)
      LsdDecision.updateComeback("'lsd_decisions/show/decisionsummary'", @decisionId)        

      #new jucachap
      if !conexion_off
      #end jucachap
        #update to the last menu option
        for i in 11..13 do
          session[:user_decisionNavigation][i]=1
        end
        if(@lsd_decision.lsd_checklist_id!=0)
          hasresources = LsdChecklist.has_resources(@lsd_decision.lsd_checklist_id)
          if !hasresources.nil? && hasresources[0].resources==1
            session[:user_decisionNavigation][14]=@lsd_decision.lsd_checklist_id
          end
        end
        LsdDecision.updateSectionCreated(session[:user_decisionNavigation], @decisionId)
      #new jucachap
      else
        LsdDecision.updateSectionCreated([1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 1, 1, 1, 0, nil, nil], @decisionId)
      end
      #end jucachap

      @selected_simon_says = 1
      
      #here is necesary for breadcrumbs
      #verify if life profile has data for using the life match tool
      @hidden_tools = Hash.new
      LsdDecision.hidetools(@decisionId, @hidden_tools)     
      
      @breadcrumb = "<a href=\""+lsd_decisions_path+"\"> #{t 'Breadcrumbs.my_decisions'}</a> <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /> 
      <a href=\""+edit_lsd_decision_path(@decisionId)+"\">#{t 'Breadcrumbs.decision_profile'} </a> <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /> 
      <a href=\""+lsd_decisions_path+"/new/tools\"> #{t 'Breadcrumbs.decision_tools'} </a> <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /> 
      <a href=\""+edit_lsd_decisionalternative_path(@decisionId)+"\">#{t 'Breadcrumbs.decision_alternatives'}</a>"    
      if(@hidden_tools["hide_scores"]==0)
        @breadcrumb = @breadcrumb+" <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /><a href=\""+edit_lsd_decisionfactor_path(@decisionId)+"\">#{t 'Breadcrumbs.decision_factors'}</a>"
      end
      if(@hidden_tools["hide_scores"]==0)
        @breadcrumb = @breadcrumb+" <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /><a href=\""+new_lsd_decisionscorefactor_path+"\">#{t 'Breadcrumbs.decision_scorefactors'}</a>"
      end
      if(@hidden_tools["hide_lifematch"]==0)
        @breadcrumb = @breadcrumb+" <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /><a href=\""+new_lsd_decisionmatchgoal_path+"\">#{t 'Breadcrumbs.decision_lifematch'}</a>"
      end
      if(@hidden_tools["hide_pointofview"]==0)
        @breadcrumb = @breadcrumb+" <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /><a href=\""+edit_lsd_decisionpointofview_path(@decisionId)+"\">#{t 'Breadcrumbs.decision_pointsofview'}</a>"
      end  
      @breadcrumb = @breadcrumb+" <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /><a href=\"#\">#{t 'Breadcrumbs.decision_simonsays'}</a>"

    
      respond_to do |format|
        #new jucachap
        if !conexion_off
        #end jucachap
          format.html # simonsays.html.erb
        #new jucachap
        else
          if alternativesTie != "foo"
            @alternatives_tie = ", \"alternatives_tie\" : \"#{alternativesTie}\""
          else
            @alternatives_tie = ""
          end
          format.html { render :text => "{\"result\" : [ { \"best_alternative_id\" : \"#{alternativeSelected}\", \"best_alternative_name\" : \"#{@alternativeName}\"#{@alternatives_tie} } ], \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\", \"status\" : \"200\" }" }
        end
        #end jucachap
      end
    end
  end
  
 #GET /lsd_decisions/show/decisionsummary
  def decisionsummary

    if !params[:disp].nil? && params[:disp].strip != "" && params[:disp] == "iphone" #validacion correcta para parametros pasados por GET
      web = 0
      params[:web] = 0
      #@request.accept = "application/json"
      @user_login = ""
      @decisionId = params[:dec_id]
      @user_public_name = ""
      @simonBubbleSays = ""
      locale = "en-US"
    else
      web = 1
      params[:web] = 1
      @user_login = session[:user_login]
      @decisionId = session[:user_decision]
      @user_public_name = session[:user_publicname]
      @simonBubbleSays = "summary_analytics"
      locale = session[:locale]
    end
    
    if web == 1 && (session[:user_decisionNewTools][0]==1 || session[:user_decisionNewTools][1]==1 || session[:user_decisionNewTools][2]==1 )
      redirect_to edit_lsd_decision_path(@decisionId)
    else
      @lsd_decision = LsdDecision.decisionresume(@decisionId)
      @alternatives = LsdDecisionalternative.listAll(@decisionId)
      @factors = LsdDecisionfactor.listAll(@decisionId)
      @lsd_personality = LsdPersonalitytype.getresumerecord(session[:user_id]) if web == 1
      @lsd_decisionstyle = LsdDecisionstyle.getdecisionstyle(session[:user_id]) if web == 1
                 
      temp = @lsd_decision.d_creationdate.to_s(:db).split(" ")
      temp2 = temp[0].split("-")
      monthtemp = (t 'date.month_names')
      
      if(locale=="en-US")
        case temp2[2].to_s
           when "01" then  dateday="st"
           when "02" then  dateday="nd"
           when "03" then  dateday="rd"
           else
              dateday="th"
        end  
        @decisionCreateDate = monthtemp[temp2[1].to_i].to_s+" "+temp2[2].to_s+"#{dateday} - "+temp2[0].to_s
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
      
      #verify which tools ara available
      @hidden_tools = Hash.new
      #inicialize hide value
      @hidden_tools["hide_scores"] = 1
      @hidden_tools["hide_lifematch"] = 1
      @hidden_tools["hide_pointofview"] = 1
      
      #available tools
      @tools = @lsd_decision.d_selectedtools_text.split "," 
              
#      @bestalternative = @lsd_decision.d_bestoption > 0 ? @name["#{@lsd_decision.d_bestoption}"] : "<span class=\"bold\">"+(t 'section.My_Decisions.txt_upps_tie')+"</span>"
  
      LsdDecision.retrieveTotals(@total, @factorsSort, actualfactors, @importance_factor, @factorsScore, @lifematch, @pointsofView, @name, @decisionId, @tools)
      
      #sort all scores
      @min_to_max = @total.sort_by {|k,v| v} #sort the hash min to max

      #best option higher than the next best option
      @percentaje= @min_to_max[@min_to_max.size-1][1]==0 ? 0 : @min_to_max[@min_to_max.size-2][1]==0 ? 100 : (((@min_to_max[@min_to_max.size-1][1].to_f/@min_to_max[@min_to_max.size-2][1].to_f)-1.to_f)*100.to_f)
      #for relative percentage bar graph
      @dividedby = @min_to_max[@min_to_max.size-1][1]==0 ? 1 : @min_to_max[@min_to_max.size-1][1]      
      @max_bar_size = 80
      @max_bar_size_new = @min_to_max[@min_to_max.size-1][1]>80 ? @max_bar_size : @min_to_max[@min_to_max.size-1][1] 
      
      #calculate score totals for summary
      @total_scores=Array.new(3,0)
      @star_scores=Array.new    
      if @tools.include?("chk_selectedtools_myscores") && (@factorsSort.size>0 && @factorsScore.size>0) 
        LsdDecision.calculateSummaryScores(@total_scores,@star_scores,@min_to_max,@factorsScore,@factorsSort,"/")
        @hidden_tools["hide_scores"] = 0
      end    
      #calculate life match totals for summary
      @total_life=Array.new(3,0)
      @star_life=Array.new
      if @tools.include?("chk_selectedtools_mylifematch") 
        LsdDecision.calculateSummaryLifeMatch(@total_life,@star_life,@min_to_max,@lifematch,"/")
        @hidden_tools["hide_lifematch"] = 0
      end
      #calculate points of view totals for summary
      @total_points=Array.new(3,0)
      @star_points=Array.new
      if @tools.include?("chk_selectedtools_mypointsofview") 
        LsdDecision.calculateSummaryPointsofView(@total_points,@star_points,@min_to_max,@pointsofView,"/")
        @hidden_tools["hide_pointofview"] = 0
      end                       
      
      @selected_summary_analytics = 1    
      #for lef menu navigation
      @decision_profile = lsd_decisions_path+"/#{@decisionId}/edit"                
      
      @sendEmailOk = flash[:emailok].nil? ? 0 : 1
          
      @breadcrumb = "<a href=\""+lsd_decisions_path+"\"> #{t 'Breadcrumbs.my_decisions'}</a> <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" />
                    <a href=\"#\">#{@lsd_decision.d_name}</a>  <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /> 
                    <a href=\"#\">#{t 'Breadcrumbs.decision_summary'} </a>"
      
      if !@lsd_personality.nil? 
        typedetails = {}
        typedetails["chk_monkey"] = ["hlp_monkey_imaginative", "hlp_monkey_creative", "hlp_monkey_crafter", "hlp_monkey_performer", "hlp_monkey_composer", "hlp_monkey_independent", "hlp_monkey_inventive", "hlp_monkey_intuitive", "hlp_monkey_inspired", "hlp_monkey_productive"]
        typedetails["chk_squirrel"] = ["hlp_squirrel_careful", "hlp_squirrel_controlled", "hlp_squirrel_conscientious", "hlp_squirrel_disciplined", "hlp_squirrel_pragmatic", "hlp_squirrel_orderly", "hlp_squirrel_cautious", "hlp_squirrel_structured", "hlp_squirrel_reliable", "hlp_squirrel_perfectionist"]
        typedetails["chk_elephant"] = ["hlp_elephant_analytical", "hlp_elephant_methodical", "hlp_elephant_practical", "hlp_elephant_scientific", "hlp_elephant_inventor", "hlp_elephant_critical_thinker", "hlp_elephant_rational", "hlp_elephant_logical", "hlp_elephant_calculating", "hlp_elephant_consistent"]
        typedetails["chk_lion"] = ["hlp_lion_gregarious", "hlp_lion_impulsive", "hlp_lion_competitive", "hlp_lion_assertive", "hlp_lion_shrewd", "hlp_lion_outgoing", "hlp_lion_ambitious", "hlp_lion_sociable", "hlp_lion_communicative", "hlp_lion_dominant"]
        typedetails["chk_bear"] = ["hlp_bear_respectful", "hlp_bear_selfdirected", "hlp_bear_private", "hlp_bear_stoic", "hlp_bear_solitary", "hlp_bear_thoughtful", "hlp_bear_dependable", "hlp_bear_cooperative", "hlp_bear_solicitous", "hlp_bear_conventional"]
        typedetails["chk_giraffe"] = ["hlp_giraffe_pleasure_seeking", "hlp_giraffe_flexible", "hlp_giraffe_adventurous", "hlp_giraffe_nonconforming", "hlp_giraffe_friendly", "hlp_giraffe_impetuous", "hlp_giraffe_impulsive", "hlp_giraffe_casual", "hlp_giraffe_unconcerned", "hlp_giraffe_relaxed"]
            
        @title_domiant = ""
        @title_alternative = ""
        typedetails.each do |key,value|   
          if(key == @lsd_personality.pt_dominanttype.to_s)
            value.each do |typedetail|
             @title_domiant += (t "section.Personality.#{typedetail}")+"<br />"
            end #end value.each 
          end #end if
          if(key == @lsd_personality.pt_alternativetype.to_s)
            value.each do |typedetail|
              @title_alternative += (t "section.Personality.#{typedetail}")+"<br />"
            end #end value.each 
          end #end if
        end #end typedetails.each        
     end #end if personality not nil
    
     @alert_nextbutton = (params[:alert] && params[:alert]=="1")? 1 : 0

      #SECTION OF RESOURCES
      @checklist_resources = LsdResource.listAll(@lsd_decision.lsd_checklist_id) if !@lsd_decision.lsd_checklist_id.nil? && @lsd_decision.lsd_checklist_id != 0
      @commissions_resources = LsdResource.listAllCommissionResources(@lsd_decision.lsd_checklist_id) if !@lsd_decision.lsd_checklist_id.nil? && @lsd_decision.lsd_checklist_id != 0
      @show_resources = (@checklist_resources.nil? || @checklist_resources.empty?) ? false : true
      #END


      #SECTION OF COMMENTS
      #ubicar aqui los mensajes relacionados a la decision actual
      @comments = false
      @total_comments = 0
      @lsd_decisioncomments = LsdDecisioncomment.find(:all, :conditions => ["lsd_decisions_id = ?", @decisionId], :order => "dc_creationdate DESC")
      if !@lsd_decisioncomments.empty?
        @comments = true
        @total_comments = @lsd_decisioncomments.size
      end
      #fin ubicar

      @likes_decision = LsdDecisionlike.find(:all, :select => "dl_like, count(dl_like) as total", :conditions => ["lsd_decisions_id = ?", @decisionId], :group => "dl_like", :order => "dl_like ASC")
      @likes_decision_2 = Array.new(@likes_decision.size)
      for like_decision in @likes_decision do
        @likes_decision_2[like_decision.dl_like-1] = like_decision.total
      end

      @like_this_decision = 0
      if !session[:user_id].nil?
        var_tmp = LsdDecisionlike.find(:first, :select => "dl_like", :conditions => ["lsd_decisions_id = ? and lsd_users_id = ?", @decisionId, session[:user_id]])
        @like_this_decision = var_tmp.nil? ? 0 : var_tmp.dl_like.to_i
        #puts @like_this_decision.inspect
      end
      #end comments section


      #se hace el render segun la necesidad especificada (webservice => json, sistema web => html)
      if web == 1
          @bestalternative = @lsd_decision.d_bestoption > 0 ? @name["#{@lsd_decision.d_bestoption}"] : "<span class=\"bold\">"+(t 'section.My_Decisions.txt_upps_tie')+"</span>"
          respond_to do |format|
            format.html # new.html.erb
          end
      else        
          @bestalternative = @lsd_decision.d_bestoption > 0 ? @name["#{@lsd_decision.d_bestoption}"] : (t 'section.My_Decisions.txt_upps_tie')
          str_resultsbyalternatives = ""

          factors_in_order = @factorsSort.sort { |a,b| b[1]<=>a[1] }

          for alter in @alternatives do
            str_resultsbyalternatives += "{ \"id\" : \"#{alter.id}\", \"name\" : \""+@name["#{alter.id}"].to_s+"\", \"results\" : [ "
            #for factor2 in @factors do
            #  str_resultsbyalternatives += "{ \"id\" : \"#{factor2.id}\", \"name\" : \"#{factor2.df_name}\", \"points\" : \""+@factorsSort["#{alter.id}_#{factor2.id}"].to_s+"\" }, "
            #end
            factors_in_order.each do |elem|
              if elem[0].split("_")[0] == alter.id.to_s
                factor_name = ""
                @factors.each{ |factor| factor_name = factor.df_name.to_s if factor.id.to_s == elem[0].split("_")[1] }
                str_resultsbyalternatives += "{ \"id\" : \"#{elem[0].split("_")[1]}\", \"name\" : \"#{factor_name}\", \"points\" : \""+elem[1].to_s+"\" }, "
              end
            end
            str_resultsbyalternatives = str_resultsbyalternatives[0, str_resultsbyalternatives.size - 2]
            str_resultsbyalternatives += " ], \"simon_points\" : \""+@factorsScore["#{alter.id}"].round(2).to_s+"\" }, "
          end
          str_resultsbyalternatives = str_resultsbyalternatives[0, str_resultsbyalternatives.size - 2]

          str_2 = ""
          (@min_to_max.size).downto(0) do |pos|
            if pos-1 >= 0
              str_2 += "{ \"id\" : \"" + @min_to_max[pos-1][0].to_s + "\", \"name\" : \""+@name["#{@min_to_max[pos-1][0]}"].to_s+"\",  \"value\" : \"" + @min_to_max[pos-1][1].round(2).to_s + "\" }, "
            end
          end
          str_2 = str_2[0, str_2.size-2]

          render :text => "{ \"result\" : [ {
                                \"decision_profile\" : [ {
                                      \"name_decision\" : \"#{@lsd_decision.d_name}\",
                                      \"date\" : \"#{@lsd_decision.d_completedate.to_s[0, 10]}\",
                                      \"description\" : \"#{@lsd_decision.d_objective}\",
                                      \"best_alternative\" : \"#{@bestalternative}\",
                                      \"tools\" : \"#{@lsd_decision.d_selectedtools_text}\"
                                                        } ],
                                \"overall_results\" : [
                                      #{str_2}
                                                       ],
                                \"results_by_alternatives\" : [
                                      #{str_resultsbyalternatives}
                                                          ]
                            } ], \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\", \"status\" : \"200\" }"
      end

    end #end else
  end
   
 #GET /lsd_decisions/show/decisionsave
  def decisionsave

    @user_login = session[:user_login]
    @decisionName = session[:user_decisionName]
    @decisionId = session[:user_decision]
    @simonBubbleSays = "decision_save"
    @locale = session[:locale]
    @lsd_decision = LsdDecision.find(@decisionId)
    
    #verify if life profile has data for using the life match tool
    @hidden_tools = Hash.new
    LsdDecision.hidetools(@decisionId, @hidden_tools)    
           
    @selected_save_decision = 1
    @back_url = lsd_decisions_path+"/show/decisionsummary" #:back
    
    @breadcrumb = "<a href=\""+lsd_decisions_path+"\"> #{t 'Breadcrumbs.my_decisions'}</a> <img src=\"/images/arrow.gif\" alt=\"..\" width=\"6\" height=\"9\" />
                  <a href=\"#\">#{@lsd_decision.d_name}</a>  <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /> 
                  <a href=\"#\">#{t 'Breadcrumbs.decision_share'} </a>"
  end
  
  def decisionoutcome
    @user_login = session[:user_login]
    @decisionName = session[:user_decisionName]
    @decisionId = session[:user_decision]
    @simonBubbleSays = "outcome"
    @jQuery = "edit_lsd_decision_#{@decisionId}"
    
    @lsd_decision = LsdDecision.find(@decisionId)
    
    #verify if life profile has data for using the life match tool
    @hidden_tools = Hash.new
    LsdDecision.hidetools(@decisionId, @hidden_tools)            
    
    @breadcrumb = "<a href=\""+lsd_decisions_path+"\"> #{t 'Breadcrumbs.my_decisions'}</a> <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" />
                  <a href=\"#\">#{@lsd_decision.d_name}</a>  <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /> 
                  <a href=\"#\">#{t 'Breadcrumbs.decision_outcome'} </a>"
                  
  end
  
  def decisionresources
    @user_login = session[:user_login]
    @decisionName = session[:user_decisionName]
    @decisionId = session[:user_decision]
    @simonBubbleSays = "resources"
    @selected_resources = 1
    
    if(!params[:chk].nil? || params[:chk].to_i > 0 )
      @checklist_resources = LsdResource.listAll(params[:chk])
      @lsd_decision = LsdDecision.find(@decisionId)

      #new jucachap [Commission Resorices]
      @commissions_resources = LsdResource.listAllCommissionResources(params[:chk].to_i)
      #end jucachap
    else
      redirect_to :back
    end    
    
    #verify if life profile has data for using the life match tool
    @hidden_tools = Hash.new
    LsdDecision.hidetools(@decisionId, @hidden_tools)
    
    @breadcrumb = "<a href=\""+lsd_decisions_path+"\"> #{t 'Breadcrumbs.my_decisions'}</a> <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" />
                  <a href=\"#\">#{@decisionName}</a>  <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /> 
                  <a href=\"#\">#{t 'Breadcrumbs.decision_resources'} </a>"           
  end

  # GET /lsd_decisions/new
  # GET /lsd_decisions/new.xml
  def new
    session[:user_decisionNavigation] =  session[:user_decisionNavigation].nil? ? Array.new(17):session[:user_decisionNavigation]
    session[:user_decisionNewTools] = session[:user_decisionNewTools].nil? ? Array.new(3):session[:user_decisionNewTools]
    @lsd_decision = LsdDecision.new   
    @lsd_checklist = LsdChecklist.listAll(session[:locale])
    
    @user_login = session[:user_login]    
    @decisionId = session[:user_decision]
    @selected_decision_profile = 1
    @jQuery = "new_lsd_decision"
    
    @hidden_tools = Hash.new
    @hidden_tools["hide_scores"] = 0
    @hidden_tools["hide_lifematch"] = 0
    @hidden_tools["hide_pointofview"] = 0
    
    @simonBubbleSays="decisionprofile"
    
    #A user selects a check list from the page Checklists
    @ch = -1
    if(!params[:ch].nil? && params[:ch].strip != "")
      @ch = params[:ch]
    end  
    
    @decision_profile = "#"    
    
    @breadcrumb = "<a href=\""+lsd_decisions_path+"\">#{t 'Breadcrumbs.my_decisions'}</a><img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /> <a href=\"#\">#{t 'Breadcrumbs.decision_profile'}</a>"
    
    respond_to do |format|
      format.html # new.html.erb
    end
  end
  
  # GET /lsd_decisions/new/tools
  # GET /lsd_decisions/new/tools.xml
  def tools    
    @lsd_decision = LsdDecision.find(session[:user_decision])
    @user_login = session[:user_login]
    @decisionId = session[:user_decision]    
    @decisionName = session[:user_decisionName]
    
    #verify if life profile has data for using the life match tool
    @disable_lifematch = ""
    @hidden_tools = Hash.new
    LsdDecision.verifyLifematch(@decisionId, @hidden_tools, session[:user_id]) 
    
    @lifematch_user_message = ""
    @recommendedtool = Hash.new
    if(@hidden_tools["hide_lifematch"]==1) #life profile does not have information
      @lifematch_user_message = (t 'section.Select_Tool.hlp_inbox_lifematch_message')
      @disable_lifematch = "disabled"
      @recommendedtool["bubble"] = "decisiontool"
      if @lsd_decision.d_importance.to_s == "opt_importance_somewhat_important" 
        @recommendedtool["tool"] = ["pointsofview"]
      end      
    else      
      LsdDecision.simonBubble(session[:user_id], @lsd_decision.d_importance.to_s, @recommendedtool)
    end 
    @simonBubbleSays=@recommendedtool["bubble"]
    @breadcrumb = "<a href=\""+lsd_decisions_path+"\">#{t 'Breadcrumbs.my_decisions'}</a><img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /> 
                    <a href=\""+edit_lsd_decision_path(@decisionId)+"\">#{t 'Breadcrumbs.decision_profile'}</a> <img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /> 
                    <a href=\"#\">#{t 'Breadcrumbs.decision_tools'}</a>"
    
    if(!@lsd_decision.d_selectedtools.nil?)
      @tools = @lsd_decision.d_selectedtools_text.split ","
    else
      @tools = []
    end    
          
    @back_url = lsd_decisions_path+"/"+session[:user_decision].to_s+"/edit"
    @selected_select_tools = 1

    #agregado por jucachap (para que no se pierdan las alternativas desde tools cuando se le da BACK en tools)
    LsdDecisionalternative.setAlter(params[:val1])
    #end.agregado
    
    respond_to do |format|
      format.html # tools.html.erb
    end    
  end

  # GET /lsd_decisions/1/edit
  def edit
    @lsd_decision = LsdDecision.find(session[:user_decision])
    @lsd_checklist = LsdChecklist.listAll(session[:locale])
    
    @user_login = session[:user_login]  
    @decisionName = session[:user_decisionName]
    @decisionId = session[:user_decision]
    
    @back_url = lsd_decisions_path
    @selected_decision_profile = 1    
    @jQuery = "edit_lsd_decision_"+session[:user_decision].to_s    
    @breadcrumb = "<a href=\""+lsd_decisions_path+"\">#{t 'Breadcrumbs.my_decisions'}</a><img src=\"/images/arrow.gif\" alt=\"..\" width=\"5\" height=\"9\" /> <a href=\"#\">#{t 'Breadcrumbs.decision_profile'}</a>"
    
    #verify if life profile has data for using the life match tool
    @hidden_tools = Hash.new
    LsdDecision.hidetools(@decisionId, @hidden_tools) 
    
    @simonBubbleSays="decisionprofile"
    @decision_profile = "#"      
    
  end

  # POST /lsd_decisions
  # POST /lsd_decisions.xml
  def create

    #----new jucachap [parametros GET enviados desde conexion movil]
    if params[:disp].nil?
      
      verify_authenticity_token #POST enviado por sistema web.

      params[:lsd_decision][:lsd_users_id] = session[:user_id]
      params[:lsd_decision][:d_language] = session[:locale]

    else
      params[:lsd_decision][:lsd_users_id] = params[:sid]
      params[:lsd_decision][:d_language] = params[:locale]
      params[:lsd_decision][:d_iphone] = 1 #identifier decisions by iphone (webservice)
    end
    #----end jucachap

    #params[:lsd_decision][:lsd_users_id] = session[:user_id]
    #params[:lsd_decision][:d_language] = session[:locale]
    session[:user_decisionLanguage] = session[:locale]
    @temp = params[:lsd_decision][:lsd_checklist_id].split "||"
    if(@temp[0].to_s == "0") #decision does not come from checklist
      session[:user_decisionName] = params[:lsd_decision][:d_name]
    else
      params[:lsd_decision][:d_name] = @temp[1]
      session[:user_decisionName] = @temp[1]
      session[:user_decisionGrydz] = @temp[2] #for grydz code if does not have the value is foo
    end
    params[:lsd_decision][:lsd_checklist_id] = @temp[0]
    params[:lsd_decision][:d_completedate]="'#{DateTime.now}'"
    
    @lsd_decision = LsdDecision.new(params[:lsd_decision])
    
    respond_to do |format|

      if @lsd_decision.save

        #new jucachap (hacer aqui el update para guardar la herramienta)
        if !params[:disp].nil? && params[:disp] == "iphone"

          session[:user_decision] = @lsd_decision.returnLastDecisionId
          LsdDecision.add_tool_off(session[:user_decision])#@lsd_decision.returnLastDecisionId)#id)
          
          LsdLifeprofilehistory.createHistory(params[:sid], session[:user_decision])
          LsdDecision.updateComeback("'lsd_decisionalternatives'", session[:user_decision])

          #format.json { render :text => "{ \"result\" : [{\"sid\" : \"#{session.session_id}\"}], \"status\" : \"200\" }" }
          format.json { render :text => "{ \"result\" : [{\"dec_id\" : \"#{session[:user_decision]}\", \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\"}], \"status\" : \"200\" }" }
        else
        #end jucachap

        session[:user_decisionNavigation][0]=1
        session[:user_decisionNavigation][1]=1
        #for is necesary for changing the secction number type
         for x in 2..14 do
           session[:user_decisionNavigation][x] = 0
         end 
         session[:user_decisionNewTools][0]=0
         session[:user_decisionNewTools][1]=0
         session[:user_decisionNewTools][2]=0
         #retrieve the decision Id inserted
         session[:user_decision] = @lsd_decision.returnLastDecisionId
         LsdLifeprofilehistory.createHistory(session[:user_id], session[:user_decision])
         LsdDecision.updateComeback("'lsd_decisions'", session[:user_decision])
         if(params[:comeback].to_s == "1")
           format.html { redirect_to lsd_decisions_path } 
         else
           format.html { redirect_to lsd_decisions_path+"/new/tools" }
         end

        #jucachap
        end
        #end.jucachap

      else
        format.html { render :action => "new" }
        #jucachap
        format.json { render :text => "{ \"result\" : [{ \"code\" : \"3\" }], \"status\" : \"500\" }" }
        #end.jucachap
      end
      
    #end

    end
  end #end def create

  # PUT /lsd_decisions/1
  # PUT /lsd_decisions/1.xml
  def update

    #new jucachap
    if !params[:disp].nil? && params[:disp].strip != "" && params[:disp] == "iphone" #validacion correcta para parametros pasados por GET

      #puts "params passed by GET"
      @lsd_decision = LsdDecision.find(params[:dec_id])

      #jucachap, january 29 / 2010. update field d_publisheddate for share and agree
      if !params[:lsd_decision][:d_public].nil? and !params[:lsd_decision][:d_useragree].nil?
        params[:lsd_decision][:d_publisheddate] = Time.now
      end

      if @lsd_decision.update_attributes(params[:lsd_decision])
          @json_resp = "{ \"result\" : [{ \"dec_id\" : \"#{params[:dec_id]}\", \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\" }], \"status\" : \"200\" }"
      else
          @json_resp = render :text => "{\"result\" : [ { \"status\" : \"500\", \"code\" : \"3\" } ] }"
      end

      respond_to do |format|
        format.json { render :text => @json_resp }
      end

    else
    verify_authenticity_token #POST enviado por sistema web.
    #end jucachap

    if(!params[:submit_decisiontools].nil?) #save selected tools
       selected_tools_array = params[:lsd_decision][:d_selectedtools]
       params[:lsd_decision][:d_selectedtools] = "'" + params[:lsd_decision][:d_selectedtools].join(",").to_s + "'"
       temp=params[:actualtools].split ","       
       redirect=0
       for a_tool in temp do
         if !params[:lsd_decision][:d_selectedtools].include?(a_tool) #verify if a tool was deleted from the decision
           redirect = 1           
           #remove the session[:user_decisionNavigation] index
           case a_tool
             when "chk_selectedtools_myscores" then  session[:user_decisionNavigation][3]=0
                                                     session[:user_decisionNavigation][5]=0 
             when "chk_selectedtools_mylifematch" then session[:user_decisionNavigation][6]=0
                                                       session[:user_decisionNavigation][7]=0   
                                                       session[:user_decisionNavigation][8]=0
                                                       session[:user_decisionNavigation][9]=0
             when "chk_selectedtools_mypointsofview" then session[:user_decisionNavigation][10]=0
           end
         end        
       end
       if redirect == 1 && session[:user_decisionNavigation][11] == 1 #decision has already selected an alternative
         redirect_to duplicatedecision(session[:user_decision], "#{params[:lsd_decision][:d_selectedtools]}",0)
       else
         respond_to do |format|      
           if(LsdDecision.updateTools(params[:lsd_decision][:d_selectedtools], session[:user_decision]))          
             session[:user_decisionNavigation][2]=1 #active tools left navigation
              blocksave=0
              if(params[:actualtools]!="")
                for a_tool in selected_tools_array do
                   if !temp.include?(a_tool) #verify if a tool was added to the decision
                     #create the session[:user_decisionNewTools] indexes
                     case a_tool
                       when "chk_selectedtools_myscores" then  session[:user_decisionNewTools][0]=1
                                          redirect_to_str = redirect_to_str.nil? ? new_lsd_decisionfactor_path : redirect_to_str
                       when "chk_selectedtools_mylifematch" then session[:user_decisionNewTools][1]=1      
                                          if session[:user_decisionNavigation][5]==1 || session[:user_decisionNavigation][9]==1 #scores or points are filled
                                            redirect_to_str = redirect_to_str.nil? ? new_lsd_decisionmatchgoal_path : redirect_to_str 
                                          end                                                       
                       when "chk_selectedtools_mypointsofview" then session[:user_decisionNewTools][2]=1
                                          if session[:user_decisionNavigation][5]==1 || session[:user_decisionNavigation][8]==1 #scores or favorite_activities are filled
                                            redirect_to_str = redirect_to_str.nil? ? new_lsd_decisionpointofview_path : redirect_to_str
                                          end                                                       
                     end #end case
                     blocksave=1                   
                   end  #end if
                end #end for tool
              end
              if(blocksave==1 && !redirect_to_str.nil?)                  
                  session[:user_decisionNavigation][11]=0 #desactive simonsays left navigation
                  session[:user_decisionNavigation][12]=0 #desactive summary left navigation
                  session[:user_decisionNavigation][13]=0 #desactive share left navigation
                  session[:user_decisionNavigation][14]=0 #desactive resources left navigation              
                  
                  LsdDecision.updateDecisionToPrivate(session[:user_decision])
                  LsdDecision.updateSectionCreated(session[:user_decisionNavigation], session[:user_decision])
                  LsdDecision.updateDecisionNewTools(session[:user_decisionNewTools], session[:user_decision])
              
                  format.html { redirect_to "#{redirect_to_str}" }
              else #end if(blocksave==1 && !redirect_to_str.nil?)
                 session[:user_decisionNavigation][1]=1 
                 LsdDecision.updateSectionCreated(session[:user_decisionNavigation], session[:user_decision])
                 if(params[:comeback].to_s == "1")
                   LsdDecision.updateComeback("'lsd_decisions/new/tools'", session[:user_decision])
                   format.html { redirect_to lsd_decisions_path }
                 else
                    if(LsdDecisionalternative.countrecords(session[:user_decision])>0)
                      format.html { redirect_to lsd_decisionalternatives_path+"/"+session[:user_decision].to_s+"/edit" }
                    else
                      format.html { redirect_to lsd_decisionalternatives_path+"/new" }
                    end           
                 end                               
              end #end else if(blocksave==1 && !redirect_to_str.nil?)
           else
             format.html { render :action => "tools" }
           end #end if actualizarTools
         end #end respond
      end    
   else # end save decision profile
      if(!params[:lsd_decision][:lsd_checklist_id].nil?)
          @temp = params[:lsd_decision][:lsd_checklist_id].split "||"
          if(@temp[0].to_s != "0") #decision come from checklist
            params[:lsd_decision][:d_name] = @temp[1]
            session[:user_decisionGrydz] = @temp[2]
          end    
          params[:lsd_decision][:lsd_checklist_id] = @temp[0]
      end            
      @lsd_decision = LsdDecision.find(params[:id])        
      respond_to do |format|
         #comes from savce and share
         if(!params[:save_decision].nil? && params[:save_decision].to_s=="1")
            if(params[:lsd_decision][:d_public].to_s=="1")
              params[:lsd_decision][:d_publisheddate]="'#{DateTime.now}'"
            else
              params[:lsd_decision][:d_publisheddate]="''"
            end
         end
  
         if((!params[:save_decision].nil? && params[:save_decision].to_s=="1") || (!params[:outcome].nil? && params[:outcome]=="1") || session[:user_decisionNavigation][11] == 0 )
         # the decision table could be updated
             if @lsd_decision.update_attributes(params[:lsd_decision])
                 if(!params[:outcome].nil? && params[:outcome]=="1")
                   format.html { redirect_to lsd_decisions_path }
                 else             
                   if(params[:comeback].to_s == "1")                
                      LsdDecision.updateComeback("'lsd_decisions'", session[:user_decision])
                      format.html { redirect_to lsd_decisions_path } 
                   else
                     if(!params[:save_decision].nil? && params[:save_decision].to_s=="1")
                       if(params[:chk].to_i>0)
                          format.html { redirect_to lsd_decisions_path+"/show/decisionresources?chk="+params[:chk] }
                       else
                          if !params[:render].nil? && params[:render].to_i == 1
                            format.html { render :text => "success from ajax" }
                          else
                            format.html { redirect_to lsd_decisions_path }
                          end
                       end
                     else
                       session[:user_decisionName] = params[:lsd_decision][:d_name]
                       format.html { redirect_to lsd_decisions_path+"/new/tools" } #the edition is from selecting tools
                     end        
                   end #end save & come back
                 end #end update come from outcome and comments
            else
                format.html { render :action => "edit" }
            end #end if update
        else #the decision does not come from share or outcome pages and has already an answer
          if ((params[:lsd_decision][:lsd_checklist_id]==@lsd_decision.lsd_checklist_id.to_s || (params[:lsd_decision][:lsd_checklist_id]=="0" && params[:lsd_decision][:d_name]==@lsd_decision.d_name)) && params[:lsd_decision][:d_importance]==@lsd_decision.d_importance.to_s && params[:lsd_decision][:d_objective]==@lsd_decision.d_objective.to_s)
            format.html { redirect_to lsd_decisions_path+"/new/tools?#{params[:lsd_decision][:lsd_checklist_id]}==#{@lsd_decision.lsd_checklist_id.to_s}&&#{params[:lsd_decision][:d_name]}==#{@lsd_decision.d_name}&&#{params[:lsd_decision][:d_importance]}==#{@lsd_decision.d_importance}&&#{params[:lsd_decision][:d_objective]}==#{@lsd_decision.d_objective}&&Says==#{session[:user_decisionNavigation][11]}" } #the edition is from selecting tools
          else
            format.html { redirect_to duplicatedecision_profile(session[:user_decision], params[:lsd_decision][:lsd_checklist_id], @lsd_decision.lsd_checklist_id, params[:lsd_decision][:d_importance], "#{params[:lsd_decision][:d_name]}", "#{@lsd_decision.d_name}", "#{params[:lsd_decision][:d_objective]}")}
          end        
        end      
      end # end respond
    end #end if submit decisiontools

    #new jucachap
    end
    #end jucachap
  end #end def update

  # DELETE /lsd_decisions/1
  # DELETE /lsd_decisions/1.xml
  def destroy

    #new jucachap
    if !params[:disp].nil? && params[:disp].strip != "" && params[:disp] == "iphone"

      @json_result = "{\"result\" : [{ \"code\" : \"2\" }], \"status\" : \"500\"}"

      if !params[:dec_id].nil?

        @lsd_decision = LsdDecision.find(params[:dec_id])
        @lsd_decision.destroy

        @json_result = "{ \"result\" : [{ \"dec_id\" : \"#{params[:dec_id]}\", \"sid\" : \"#{@cod_verify_iphone}-#{params[:sid]}\" }], \"status\" : \"200\" }"
      end

    else
      verify_authenticity_token #DELETE enviado por sistema web.
    #end jucachap

      @lsd_decision = LsdDecision.find(params[:id])
      @lsd_decision.destroy

    #new jucachap
    end
    #end jucachap

    respond_to do |format|
      format.html { redirect_to(lsd_decisions_url) }
      format.json { render :text => @json_result }
    end
  end

  #COMMENTS DECISIONS

  def commentdecision

    #poner aqui la logica para guardar los datos del mensaje enviado!!
    @lsd_decisioncomment = LsdDecisioncomment.new(params[:lsd_decisioncomments])
    #@owner_this_decision = !(LsdDecision.find(:all, :conditions => ["lsd_users_id = ? and id = ?", session[:user_id], @decisionId]).empty?)
    #puts @lsd_decisioncomment.inspect

    if @lsd_decisioncomment.save
      #si se guardo el post se envia un email de notificacion
      @lsd_decision = LsdDecision.find(params[:lsd_decisioncomments][:lsd_decisions_id], :select => "lsd_users_id, d_name")
      @owner_decision = LsdUser.find(:first, :select => "id, login", :conditions => ["id = ?", @lsd_decision.lsd_users_id])
      @login = @owner_decision.login
      @email_send = params[:lsd_decisioncomments][:dc_email]
      @name = params[:lsd_decisioncomments][:dc_name]
      @message = params[:lsd_decisioncomments][:dc_message]
      
      @id_decision = params[:lsd_decisioncomments][:lsd_decisions_id]
      @name_decision = @lsd_decision.d_name

      #{cuando el comentario es a una decision de otro usuario se le envia mail de notificacion}
      string_add = ""
      if session[:user_id].to_s != @owner_decision.id.to_s
        LsdEmailer.deliver_sendcommentaboutyourdecision(@login, @login, (t 'Emailer.commentaboutyourdecision.txt_commenttitle'), session[:locale], @name, @email_send, @message, @name_decision, @id_decision)
      else
        #como el usuario q hizo el comment es el mismo due�o de la decision, se identifica el comment como owner.
        @lsd_decisioncomment.dc_owner = 1
        if @lsd_decisioncomment.save
          string_add = "&nbsp;(#{t 'section.Summary_Analytics.txt_comment_owner'})"
          #si el comment se hizo desde summary se envia mail de notificacion a todos los que han escrito comments except to author.
          if !params[:replyall].nil?
              if params[:replyall].to_s == "on"
                  @emails_comments = LsdDecisioncomment.find(:all, :select => "dc_email", :conditions => ["lsd_decisions_id = ? and not dc_email = ?", @id_decision, @login], :group => "dc_email")
                  list_of_emails = ""
                  for email in @emails_comments do
                      list_of_emails += email.dc_email.to_s + ","
                  end
                  LsdEmailer.deliver_replyownercomment(list_of_emails[0, list_of_emails.size-1], (t 'Emailer.replydecision.txt_commenttitlereply'), @name_decision, @id_decision, session[:locale])
              end
          end
        end
      end
    end

    @totalsize = LsdDecisioncomment.find(:first, :select => "count(*) as totalsize", :conditions => ["lsd_decisions_id = ?" + (params[:summary].nil? ? " and state = 'active'" : ""), @id_decision])

    #redirect_to "/lsd_decisions/show/"+params[:lsd_decisioncomments][:lsd_decisions_id]#decision_id.to_s
    @table_resp = "<table width=\"689\">
                    <tr>
                      <td><strong>#{@name}#{string_add}</strong><br />
                      <small>one second ago</small></td>" +
                      (params[:summary].nil? ? "" : "<td align=\"right\"><div id=\"link_reportabuse_#{@lsd_decisioncomment.id}\"><a href=\"/lsd_decisions/destroycommentdecision/#{@lsd_decisioncomment.id}\" onclick=\"return confirm('#{t('section.Summary_Analytics.txt_confirm_delete')}');\">#{t('section.Summary_Analytics.lnk_delete_comment')}</a></div></td>") +
                    "</tr>
                    <tr>
                      <td class=\"table_comments\" " + (params[:summary].nil? ? "" : "colspan=\"2\"") + ">#{@message}</td>
                    </tr>
                   </table>||#{t('section.Summary_Analytics.title_section_comments')}&nbsp;(#{@totalsize.totalsize})"
    
    respond_to do |format|
      format.html { render :text => @table_resp }
    end
  end

  def destroycommentdecision

    @lsd_decisioncomment = LsdDecisioncomment.find(params[:id])
    @lsd_decisioncomment.destroy
    
    respond_to do |format|
      format.html { redirect_to "/lsd_decisions/show/decisionsummary#summarycomments" }
    end
  end

  def reportabusecomment

    if LsdEmailer.deliver_reportabusecomment(params[:public_name], params[:user_login], params[:decision_id], params[:dc_name], params[:dc_email], params[:comment])
      @lsd_decisioncomment = LsdDecisioncomment.find(:first, :conditions => ["id = ?", params[:id]])
      @lsd_decisioncomment.state = "reported"
      @lsd_decisioncomment.save
      #puts @lsd_decisioncomment.class
    end

    respond_to do |format|
      format.html { render :text => t('section.Summary_Analytics.txt_alert_reportabuse_comment').to_s }
    end
  end

  #LIKES UNLIKES

  def likedecision

    @lsd_decisionlike = LsdDecisionlike.new(params[:lsd_decisionlikes])
    @count_likes = LsdDecisionlike.find(:all, :select => "id", :conditions => ["lsd_users_id = ? AND lsd_decisions_id = ?", params[:lsd_decisionlikes][:lsd_users_id], params[:lsd_decisionlikes][:lsd_decisions_id]])
    if @count_likes.empty? || params[:lsd_decisionlikes][:lsd_users_id].to_i == 0
      @lsd_decisionlike.save
      if params[:lsd_decisionlikes][:lsd_users_id].to_i == 0
        if cookies[:local_like].nil?
          cookies[:local_like] = params[:lsd_decisionlikes][:lsd_decisions_id].to_s + "&" + params[:lsd_decisionlikes][:dl_like].to_s#request.remote_ip
        else
          cookies[:local_like] = cookies[:local_like].to_s + "$" + params[:lsd_decisionlikes][:lsd_decisions_id].to_s + "&" + params[:lsd_decisionlikes][:dl_like].to_s
        end
      end
      #puts cookies[:local_like].to_s
    else
      #@lsd_decisionlike = LsdDecisionlike.find(@count_likes[0][:id])
      LsdDecisionlike.update_all("dl_like = '#{params[:lsd_decisionlikes][:dl_like]}'", "id = '#{@count_likes[0][:id]}'")
    end
    #puts "esta es la decision: #{@count_likes.inspect}" if !@count_likes.empty?
    #puts session.inspect

    like_resp = ""
    case params[:lsd_decisionlikes][:dl_like].to_s
      when "1"
        like_resp = t('section.Summary_Analytics.txt_decision_like') + "&nbsp;&nbsp;"
      when "2"
        like_resp = t('section.Summary_Analytics.txt_decision_unlike') + "&nbsp;&nbsp;"
      when "3"
        like_resp = t('section.Summary_Analytics.txt_decision_notknow') + "&nbsp;&nbsp;"
      else
        like_resp = ""
    end

    respond_to do |format|
      format.html { render :text => like_resp }#"You like this decision!" }
    end
    
  end

  
  #---------------------------------------------------------------------------------------------------------------------------      
  private
  #verify if the user session exist If nor go to home
  #def verifyuser
  #  check = LsdUser.checkSession(session[:user_id], (t 'Emailer.simonURL'))
  #  if( check == 0)
  #   ""
  #  else
  #    flash[:checksession]=1
  #   redirect_to (check)
  #  end
  #end #end verifyuser
  
  #duplicate decision form update tools
  def duplicatedecision (decision, tools, existfactors)
    session[:user_decision] = LsdDecision.duplicatedecision(decision,"#{tools}",existfactors)
    LsdLifeprofilehistory.createHistory(session[:user_id], session[:user_decision])
    session[:user_decisionName]="COPY-"+session[:user_decisionName]
    session[:user_decisionNavigation] =  Array.new(17,0)
    session[:user_decisionNavigation][0]=1
    session[:user_decisionNavigation][1]=1
    session[:user_decisionNavigation][2]=1
    session[:user_decisionNavigation][3]=existfactors
    session[:user_decisionNavigation][4]=1
    session[:factorflag]=0 #1: summary enable
    
    edit_lsd_decisionalternative_path(decision)          
  end
  
  #duplicate decision form update tools
  def duplicatedecision_complete (decision, existfactors)
    session[:user_decision] = LsdDecision.duplicatedecision_complete(decision, existfactors)
    LsdLifeprofilehistory.createHistory(session[:user_id], session[:user_decision])
    session[:user_decisionNavigation] =  Array.new(17,0)
    session[:user_decisionNavigation][0]=1 #decision profile
    session[:user_decisionNavigation][1]=1 #decision tools
    session[:user_decisionNavigation][2]=1 #decision alternatives
    session[:user_decisionNavigation][3]=existfactors #factors
    session[:user_decisionNavigation][4]=1 #decision process
    session[:factorflag]=0 #1: summary enable

    session[:user_decisionName]="COPY-"+session[:user_decisionName]
    
    lsd_decisions_path+"/show/decisionprocess"
  end
  
  #duplicate decision form update tools
  def duplicatedecision_profile (decision, checklist_new, checklist_old, importance, name_new, name_old, objective)    
    session[:user_decisionName]= (name_new==name_old) ? "COPY-"+session[:user_decisionName] : name_new 
    if checklist_new.to_s == checklist_old.to_s #change the importance or the name are not from checklist      
      existfactors = session[:user_decisionNavigation][3]
      session[:user_decision] = LsdDecision.duplicatedecision_profile_plus_alternatives(decision, importance, "#{session[:user_decisionName]}", "#{objective}", existfactors)
      session[:user_decisionNavigation] =  Array.new(17,0)
      session[:user_decisionNavigation][0]=1 #decision profile
      session[:user_decisionNavigation][1]=1 #decision tools
      session[:user_decisionNavigation][2]=1 #decision alternatives
      session[:user_decisionNavigation][3]=existfactors #factors
      session[:user_decisionNavigation][4]=1 #decision process
    else      
      # new decision checklist 
      session[:user_decision] = LsdDecision.duplicatedecision_profile_only(decision, checklist_new, importance, "#{session[:user_decisionName]}", "#{objective}")
      session[:user_decisionNavigation] =  Array.new(17,0)
      session[:user_decisionNavigation][0]=1 #decision profile
      session[:user_decisionNavigation][1]=1 #decision tools
      session[:user_decisionNavigation][2]=1 #decision alternatives
    end  
    LsdLifeprofilehistory.createHistory(session[:user_id], session[:user_decision])            
    session[:factorflag]=0 #1: summary enable
    
    lsd_decisions_path+"/new/tools"
  end
  
end #end controller
