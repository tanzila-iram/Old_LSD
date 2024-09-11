class LsdDecisionpointofviewsController < ApplicationController
  before_filter :verifyuser
  
  # GET /lsd_decisionpointofviews
  # GET /lsd_decisionpointofviews.xml
  def index      
      redirect_to "/"
  end

  # GET /lsd_decisionpointofviews/1
  # GET /lsd_decisionpointofviews/1.xml
  def show
    redirect_to "/"
  end

  # GET /lsd_decisionpointofviews/new
  # GET /lsd_decisionpointofviews/new.xml
  def new
    if (LsdDecisionpointofview.countrecords(session[:user_decision]) > 0)
      redirect_to edit_lsd_decisionpointofview_path(session[:user_decision])
    else
      @user_login = session[:user_login]
      @decisionName = session[:user_decisionName]  
      @decisionId = session[:user_decision]
      
      @lsd_decisionpointofview = LsdDecisionpointofview.new      
      @lsd_alternatives = LsdDecisionalternative.listAll(@decisionId)
      
      @simonBubbleSays = "matchpointofview_1"      
      @jQuery = "new_lsd_decisionpointofview"            
      
      #verify if life profile has data for using the life match tool
      @hidden_tools = Hash.new
      LsdDecision.hidetools(@decisionId, @hidden_tools)    
      
      @back = new_lsd_decisionalternative_path
      if(@hidden_tools["hide_scores"]==0) 
        @back = new_lsd_decisionscorefactor_path
      end
      if(@hidden_tools["hide_lifematch"]==0) 
        @back = edit_lsd_decisionmatchactivity_path(@decisionId)
      end      
      
      respond_to do |format|
        format.html # new.html.erb  
      end
    end
  end

  # GET /lsd_decisionpointofviews/1/edit
  def edit
    @user_login = session[:user_login]
    @decisionName = session[:user_decisionName]  
    @decisionId = session[:user_decision]
    
    @lsd_decisionpointofview = LsdDecisionpointofview.listAll(@decisionId)
    @lsd_alternatives = LsdDecisionalternative.listAll(@decisionId)
    
    #for checkboxes
    @matchPoints = Hash.new
    for match in @lsd_decisionpointofview do
      @matchPoints[match.lsd_decisionalternatives_id]  = match.dpv_match
    end            
    
    @simonBubbleSays = "matchpointofview_1"    
    @jQuery = "edit_lsd_decisionpointofview_"+@decisionId.to_s    
    
    #verify if life profile has data for using the life match tool
    @hidden_tools = Hash.new
    LsdDecision.hidetools(@decisionId, @hidden_tools)    
    
    @back = new_lsd_decisionalternative_path
    if(@hidden_tools["hide_scores"]==0) 
      @back = new_lsd_decisionscorefactor_path
    end
    if(@hidden_tools["hide_lifematch"]==0) 
      @back = edit_lsd_decisionmatchactivity_path(@decisionId)
    end    
    
  end

  # POST /lsd_decisionpointofviews
  # POST /lsd_decisionpointofviews.xml
  def create
    @temp = params[:alternatives].split(":")
    i = 1
    params[:lsd_decisionpointofview][:lsd_decisions_id] = session[:user_decision]
    for alternative in @temp do
      params[:lsd_decisionpointofview][:lsd_decisionalternatives_id] = alternative
      params[:lsd_decisionpointofview][:dpv_total] = (params[:"#{alternative}"].nil?) ? 0 : (params[:"#{alternative}"].size) * 5
      params[:lsd_decisionpointofview][:dpv_match] = (params[:"#{alternative}"].nil?) ? "" : params[:"#{alternative}"].join(":")
      @lsd_decisionpointofview = LsdDecisionpointofview.new(params[:lsd_decisionpointofview])
      if( !@lsd_decisionpointofview.save )
        i = 0
      end      
    end

    respond_to do |format|
      if (i == 1 )
        if(session[:user_decisionNewTools][2]==1)
           session[:user_decisionNewTools][2]=0
           LsdDecision.updateDecisionNewTools(session[:user_decisionNewTools], session[:user_decision])
        end
        session[:user_decisionNavigation][10]=1
        LsdDecision.updateSectionCreated(session[:user_decisionNavigation], session[:user_decision])
        
        if(params[:comeback].to_s == "1")          
          LsdDecision.updateComeback("'lsd_decisionpointofviews'", session[:user_decision])
          format.html { redirect_to lsd_decisions_path }
        else 
          #The factor score is not completed and it is blocked
          if(session[:factorflag]==1)
            format.html { redirect_to new_lsd_decisionscorefactor_path }
          else
            format.html { redirect_to lsd_decisions_path + "/show/simonsays" }
          end          
        end #end if save and comeback
      else
        format.html { redirect_to lsd_decisionpointofviews_path+"/new" }
      end
    end
  end

  # PUT /lsd_decisionpointofviews/1
  # PUT /lsd_decisionpointofviews/1.xml
  def update
    @temp = params[:alternatives].split(":")
    for alternative in @temp do      
      @total = (params[:"#{alternative}"].nil?) ? 0 : (params[:"#{alternative}"].size) * 5
      @match = (params[:"#{alternative}"].nil?) ? "" : params[:"#{alternative}"].join(":")
      LsdDecisionpointofview.updatePointofviewMatch(@match, @total, alternative) 
      if(LsdDecisionpointofview.existrecord(session[:user_decision],alternative) == 0)        
        params[:lsd_decisionpointofview][:lsd_decisions_id] = session[:user_decision]
        params[:lsd_decisionpointofview][:lsd_decisionalternatives_id] = alternative
        params[:lsd_decisionpointofview][:dpv_total] = @total
        params[:lsd_decisionpointofview][:dpv_match] = @match 
        @lsd_decisionpointofview = LsdDecisionpointofview.new(params[:lsd_decisionpointofview])
        @lsd_decisionpointofview.save
      end
    end #end for    
    if(params[:comeback].to_s == "1")
       LsdDecision.updateComeback("'lsd_decisionpointofviews'", session[:user_decision])
       redirect_to lsd_decisions_path
    else 
       #The factor score is not completed and it is blocked
       if(session[:factorflag]==1)
         redirect_to new_lsd_decisionscorefactor_path
       else
         redirect_to lsd_decisions_path + "/show/simonsays"
       end     
    end #end save and comeback
  
  end

  # DELETE /lsd_decisionpointofviews/1
  # DELETE /lsd_decisionpointofviews/1.xml
  def destroy
    @lsd_decisionpointofview = LsdDecisionpointofview.find(params[:id])
    @lsd_decisionpointofview.destroy

    respond_to do |format|
      format.html { redirect_to(lsd_decisionpointofviews_url) }
      format.xml  { head :ok }
    end
  end

end#end controller
