class LsdDecisionmatchsituationsController < ApplicationController
  before_filter :verifyuser
  
  # GET /lsd_decisionmatchsituations
  # GET /lsd_decisionmatchsituations.xml
  def index
      redirect_to "/"
  end

  # GET /lsd_decisionmatchsituations/1
  # GET /lsd_decisionmatchsituations/1.xml
  def show
    redirect_to "/"
  end

  # GET /lsd_decisionmatchsituations/new
  # GET /lsd_decisionmatchsituations/new.xml
  def new    
    @lsd_situations = LsdCurrentsituation.listAll(session[:user_id])
    @count = LsdDecisionmatchsituation.countrecords(session[:user_decision])
    if(@lsd_situations.size == @count)
      @lsd_decisionmatchsituation = LsdDecisionmatchsituation.listAll(session[:user_decision])
      redirect_to lsd_decisionmatchsituations_path+"/"+@lsd_decisionmatchsituation[0][:lsd_currentsituations_id].to_s+"/edit" 
    else
      @user_login = session[:user_login]
      @decisionName = session[:user_decisionName]  
      @decisionId = session[:user_decision]
      
      #create new instance
      @lsd_decisionmatchsituation = LsdDecisionmatchsituation.new
      @lsd_alternatives = LsdDecisionalternative.listAll(@decisionId)    
      
      @actualSituation = @lsd_situations[@count][:id]
      @actualSituation_name = @lsd_situations[@count][:cs_currentsituation]
      @actualSituation_importance = @lsd_situations[@count][:cs_importancelevel]
            
      @simonBubbleSays = "matchsituations"      
      @jQuery = "new_lsd_decisionmatchsituation"
  
      #verify if life profile has data for using the life match tool
      @hidden_tools = Hash.new
      LsdDecision.hidetools(@decisionId, @hidden_tools)
      
      @back_url = @count==0 ? new_lsd_decisionmatchgoal_path :  edit_lsd_decisionmatchsituation_path(@lsd_situations[@count-1][:id])      
           
      respond_to do |format|
        format.html # new.html.erb
      end
    end
  end

  # GET /lsd_decisionmatchsituations/1/edit
  def edit    
    @user_login = session[:user_login]
    @decisionName = session[:user_decisionName]  
    @decisionId = session[:user_decision]
    
    @lsd_situations = LsdCurrentsituation.listAll(session[:user_id])
    @lsd_alternatives = LsdDecisionalternative.listAll(@decisionId)
    
    @actualSituation = params[:id]
    @SituationInfo = LsdCurrentsituation.find(@actualSituation)
    @actualSituation_name = @SituationInfo.cs_currentsituation
    @actualSituation_importance = @SituationInfo.cs_importancelevel
    
    @situations = @lsd_situations[0][:id].to_s
    @count = 1
    @previousGoal = 0
    for i in 1 .. @lsd_situations.size-1 do
        @situations = @situations + "|" + @lsd_situations[i][:id].to_s
        if(@actualSituation.to_s == @lsd_situations[i][:id].to_s)
          @count = i+1
          @previousGoal = @lsd_situations[i-1][:id]
        end
    end    
    
    #split alternatives match
    @matchAlternatives_list = LsdDecisionmatchsituation.getMatch(@actualSituation, @decisionId)
    @matchAlternatives = (@matchAlternatives_list=="")? []:@matchAlternatives_list.split(":")        
    
    @simonBubbleSays = "matchsituations"    
    @jQuery = "edit_lsd_decisionmatchsituation_"+@actualSituation.to_s
    
    #verify if life profile has data for using the life match tool
    @hidden_tools = Hash.new
    LsdDecision.hidetools(@decisionId, @hidden_tools)
    
  end

  # POST /lsd_decisionmatchsituations
  # POST /lsd_decisionmatchsituations.xml
  def create
    @temp = params[:lsd_decisionmatchsituation][:dms_alternativesmatch].nil? ? [] : params[:lsd_decisionmatchsituation][:dms_alternativesmatch]
    @situationtotal = LsdCurrentsituation.countrecords(session[:user_id])
    
    params[:lsd_decisionmatchsituation][:lsd_decisions_id] = session[:user_decision]
    params[:lsd_decisionmatchsituation][:dms_alternativesmatch] = (params[:lsd_decisionmatchsituation][:dms_alternativesmatch].nil?) ? "" : params[:lsd_decisionmatchsituation][:dms_alternativesmatch].join(":")
    
    @lsd_decisionmatchsituation = LsdDecisionmatchsituation.new(params[:lsd_decisionmatchsituation])

    respond_to do |format|
      if @lsd_decisionmatchsituation.save
        for alternative in @temp do
          LsdDecisionlifematch.updateAlternativeSituationTotal(alternative, @situationtotal.to_i-(params[:cs_importance].to_i-1))
        end
        session[:user_decisionNavigation][7]=1
        LsdDecision.updateSectionCreated(session[:user_decisionNavigation], session[:user_decision])        
         
        if(params[:comeback].to_s == "1")
           LsdDecision.updateComeback("'lsd_decisionmatchsituations'", session[:user_decision])
           format.html { redirect_to lsd_decisions_path } 
        else
          if(LsdDecisionmatchsituation.countrecords(session[:user_decision]) == @situationtotal)
            #goto match currentsituation
            format.html { redirect_to lsd_decisionmatchpersonalities_path + "/new"  }
          else
            format.html { redirect_to lsd_decisionmatchsituations_path + "/new"  }
          end 
        end # end if save and comeback
      else
        format.html { render :action => "new" }
      end
    end
  end

  # PUT /lsd_decisionmatchsituations/1
  # PUT /lsd_decisionmatchsituations/1.xml
  def update
    if (params[:lsd_decisionmatchsituation][:dms_alternativesmatch][0]=="") 
      params[:lsd_decisionmatchsituation][:dms_alternativesmatch].delete_at(0)  
    end
  
    @temp =  (params[:lsd_decisionmatchsituation][:dms_alternativesmatch].size > 0) ? params[:lsd_decisionmatchsituation][:dms_alternativesmatch] : []
    @situationstotal = LsdCurrentsituation.countrecords(session[:user_id])
    @old_alternatives = params[:matchalternatives]=="" ? [] : params[:matchalternatives].split(":")
    
    params[:lsd_decisionmatchsituation][:dms_alternativesmatch] = (params[:lsd_decisionmatchsituation][:dms_alternativesmatch].size > 0) ? params[:lsd_decisionmatchsituation][:dms_alternativesmatch].join(":") : ""

    respond_to do |format|
      if LsdDecisionmatchsituation.updateSituationMatch(params[:lsd_decisionmatchsituation][:dms_alternativesmatch], params[:id], session[:user_decision])
        #for each alternative update alternative total
        @total = @situationstotal.to_i-(params[:cs_importance].to_i-1)
        
        for alternative in @temp do
          if(@old_alternatives.include?("#{alternative}"))
            @old_alternatives.delete("#{alternative}")
          else  
            LsdDecisionlifematch.updateAlternativeSituationTotal(alternative, @total)
          end
        end #end for alternative        

        #remove the total from alternatives un-matched
        for alternative in @old_alternatives do
          LsdDecisionlifematch.updateAlternativeSituationTotal_set(alternative, @total)
        end
        
        @situationsArray = params[:situations].split("|")  #come by id|id|id
        @situation_index = @situationsArray.index(params[:id])
        LsdDecision.updateComeback("'lsd_decisionmatchsituations'", session[:user_decision])
        if(@situationsArray.size-1 == @situation_index)          
          if(LsdDecisionmatchpersonality.existrecord(session[:user_decision])>0)
            format.html { redirect_to lsd_decisionmatchpersonalities_path+"/"+session[:user_decision].to_s+"/edit"  }
          else
            format.html { redirect_to new_lsd_decisionmatchpersonality_path  }            
          end            
        else
          if(LsdDecisionmatchsituation.countrecords(session[:user_decision]) < @situationstotal)
            format.html { redirect_to new_lsd_decisionmatchsituation_path  }
          else
            format.html { redirect_to lsd_decisionmatchsituations_path+"/"+@situationsArray[@situation_index+1].to_s+"/edit"  }
          end          
        end         
      else
        format.html { redirect_to lsd_decisionmatchsituations_path+"/"+params[:id].to_s+"/edit" }

        #format.html { render :action => "edit" }        
      end
    end
  end

  # DELETE /lsd_decisionmatchsituations/1
  # DELETE /lsd_decisionmatchsituations/1.xml
  def destroy
    @lsd_decisionmatchsituation = LsdDecisionmatchsituation.find(params[:id])
    @lsd_decisionmatchsituation.destroy

    respond_to do |format|
      format.html { redirect_to(lsd_decisionmatchsituations_url) }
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
