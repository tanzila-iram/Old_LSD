class LsdDecisionmatchactivitiesController < ApplicationController
  before_filter :verifyuser
  
  # GET /lsd_decisionmatchactivities
  # GET /lsd_decisionmatchactivities.xml
  def index      
      redirect_to "/"
  end

  # GET /lsd_decisionmatchactivities/1
  # GET /lsd_decisionmatchactivities/1.xml
  def show
    redirect_to "/"
  end

  # GET /lsd_decisionmatchactivities/new
  # GET /lsd_decisionmatchactivities/new.xml
  def new
    @lsd_alternatives = LsdDecisionalternative.listAll(session[:user_decision])
    if(LsdDecisionmatchactivity.existrecord(session[:user_decision],@lsd_alternatives[0][:id])==1)      
      redirect_to edit_lsd_decisionmatchactivity_path(session[:user_decision])
    else           
      @user_login = session[:user_login]
      @decisionName = session[:user_decisionName] 
      @decisionId = session[:user_decision]
      
      @lsd_decisionmatchactivity = LsdDecisionmatchactivity.new
      @lsd_activities = LsdFavoriteactivity.listAll(session[:user_id])    
            
      @simonBubbleSays = "matchactivities"      
      @jQuery = "new_lsd_decisionmatchactivity"
  
      #verify if life profile has data for using the life match tool
      @hidden_tools = Hash.new
      LsdDecision.hidetools(@decisionId, @hidden_tools)
      
      #verify next tool
      if(@hidden_tools["hide_pointofview"]==0) #point of view tool is selected
         @next_section = "Match_Points_of_View.title_match_factspoints"
      else
         @next_section = "Decision_Processing.title_goTo"
      end
      
      respond_to do |format|
        format.html # new.html.erb
        format.xml  { render :xml => @lsd_decisionmatchactivity }
      end
    end 
  end

  # GET /lsd_decisionmatchactivities/1/edit
  def edit
    @user_login = session[:user_login]
    @decisionName = session[:user_decisionName] 
    @decisionId = session[:user_decision]
    
    @lsd_decisionmatchactivity = LsdDecisionmatchactivity.listAll(params[:id])
    
    @lsd_activities = LsdFavoriteactivity.listAll(session[:user_id])
    @lsd_alternatives = LsdDecisionalternative.listAll(@decisionId)
    
    #for checkboxes
    @matchActivities = Hash.new
    for match in @lsd_decisionmatchactivity do
      @matchActivities[match.lsd_decisionalternatives_id]  = match.dma_activities
    end        
    
    @simonBubbleSays = "matchactivities"    
    @jQuery = "edit_lsd_decisionmatchactivity_#{@decisionId}"

    #verify if life profile has data for using the life match tool
    @hidden_tools = Hash.new
    LsdDecision.hidetools(@decisionId, @hidden_tools)
        
  end

  # POST /lsd_decisionmatchactivities
  # POST /lsd_decisionmatchactivities.xml
  def create
    @temp = params[:alternatives].split(":")
    @tempActivities = params[:activities].split(":")
    i = 1    
    params[:lsd_decisionmatchactivity][:lsd_decisions_id] = session[:user_decision]
    for alternative in @temp do
      total = 0
      params[:lsd_decisionmatchactivity][:lsd_decisionalternatives_id] = alternative
      value = @tempActivities.size
      for activity in @tempActivities do
        if( !params[:"#{alternative}"].nil? && params[:"#{alternative}"].include?(activity) )
          total = total + value
        end
        value = value - 1
      end #end for activity for calculate total
      params[:lsd_decisionmatchactivity][:dma_activities] = params[:"#{alternative}"].nil? ? "" : params[:"#{alternative}"].join(":")
      @lsd_decisionmatchactivity = LsdDecisionmatchactivity.new(params[:lsd_decisionmatchactivity])
      if(@lsd_decisionmatchactivity.save)        
        LsdDecisionlifematch.updateAlternativeActivityTotal(alternative, total)
        
        session[:user_decisionNavigation][9]=1
        LsdDecision.updateSectionCreated(session[:user_decisionNavigation], session[:user_decision])        
      else
        i = 0
      end #end if save
    end #end for alternative
    
    respond_to do |format|
      if i == 1
        if(session[:user_decisionNewTools][1]==1)
           session[:user_decisionNewTools][1]=0
           LsdDecision.updateDecisionNewTools(session[:user_decisionNewTools], session[:user_decision])
        end
        if(params[:comeback].to_s == "1")
            LsdDecision.updateComeback("'lsd_decisionmatchactivities'", session[:user_decision])
            format.html { redirect_to lsd_decisions_path } 
        else 
            #verify if life profile has data for using the life match tool
            @hidden_tools = Hash.new
            LsdDecision.hidetools(session[:user_decision], @hidden_tools)
            if(@hidden_tools["hide_pointofview"]==0) #point of view tool is selected
               if(LsdDecisionpointofview.countrecords(session[:user_decision])>0)
                   format.html { redirect_to edit_lsd_decisionpointofview_path(session[:user_decision]) }
               else
                   format.html { redirect_to new_lsd_decisionpointofview_path }
               end
            else # redirect to process complete page
              #The factor score is not completed and it is blocked
              if(session[:factorflag]==1)
                format.html { redirect_to new_lsd_decisionscorefactor_path }
              else
                format.html { redirect_to lsd_decisions_path+"/show/simonsays" }
              end               
            end #point of view is not a selected tool        
        end #end if save and comeback        
      else
        format.html { redirect_to new_lsd_decisionmatchactivity_path }
      end
    end
  end

  # PUT /lsd_decisionmatchactivities/1
  # PUT /lsd_decisionmatchactivities/1.xml
  def update
   @temp = params[:alternatives].split(":")
    @tempActivities = params[:activities].split(":")
    for alternative in @temp do
      total = 0      
      value = @tempActivities.size
      for activity in @tempActivities do
        if( !params[:"#{alternative}"].nil? && params[:"#{alternative}"].include?(activity) )
          total = total + value
        end
        value = value - 1
      end #end for activity for calcula total
      @temp = params[:"#{alternative}"].nil? ? "" : params[:"#{alternative}"].join(":")
      LsdDecisionmatchactivity.updateActivitiesMatch(@temp, alternative)
            
      if(LsdDecisionmatchactivity.existrecord(session[:user_decision],alternative) == 0)        
        params[:lsd_decisionmatchactivity][:lsd_decisions_id] = session[:user_decision]
        params[:lsd_decisionmatchactivity][:lsd_decisionalternatives_id] = alternative
        params[:lsd_decisionmatchactivity][:dma_activities] = @temp
        @lsd_decisionmatchactivity = LsdDecisionmatchactivity.new(params[:lsd_decisionmatchactivity])
        @lsd_decisionmatchactivity.save
      end
            
      LsdDecisionlifematch.updateAlternativeActivityTotal(alternative, total)      
    end #end for alternative    
        
    if(params[:comeback].to_s == "1")
      LsdDecision.updateComeback("'lsd_decisionmatchactivities'", session[:user_decision])
      redirect_to lsd_decisions_path
    else 
      #verify if life profile has data for using the life match tool
     @hidden_tools = Hash.new
      LsdDecision.hidetools(session[:user_decision], @hidden_tools)
      if(@hidden_tools["hide_pointofview"]==0) #point of view tool is selected
        if(LsdDecisionpointofview.countrecords(session[:user_decision])>0)
          redirect_to edit_lsd_decisionpointofview_path(session[:user_decision])
        else
          redirect_to lsd_decisionpointofviews_path+"/new"
        end
      else # redirect to process complete page
        #The factor score is not completed and it is blocked
        if(session[:factorflag]==1)
          redirect_to new_lsd_decisionscorefactor_path
        else
          redirect_to lsd_decisions_path+"/show/simonsays"
        end               
      end #point of view is not a selected tool  
    end #end if save and comeback
    
  end

  # DELETE /lsd_decisionmatchactivities/1
  # DELETE /lsd_decisionmatchactivities/1.xml
  def destroy
    @lsd_decisionmatchactivity = LsdDecisionmatchactivity.find(params[:id])
    @lsd_decisionmatchactivity.destroy

    respond_to do |format|
      format.html { redirect_to(lsd_decisionmatchactivities_url) }
      format.xml  { head :ok }
    end
  end
  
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
