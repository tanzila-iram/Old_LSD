class LsdDecisionmatchpersonalitiesController < ApplicationController
  before_filter :verifyuser
  
  # GET /lsd_decisionmatchpersonalities
  # GET /lsd_decisionmatchpersonalities.xml
  def index
      redirect_to "/"
  end

  # GET /lsd_decisionmatchpersonalities/1
  # GET /lsd_decisionmatchpersonalities/1.xml
  def show
    redirect_to "/"
  end

  # GET /lsd_decisionmatchpersonalities/new
  # GET /lsd_decisionmatchpersonalities/new.xml
  def new
    if LsdDecisionmatchpersonality.existrecord(session[:user_decision]) == 0
      @user_login = session[:user_login]
      @decisionName = session[:user_decisionName] 
      @decisionId = session[:user_decision]
      
      @lsd_decisionmatchpersonality = LsdDecisionmatchpersonality.new
      @lsd_personality = LsdPersonalitytype.getresumerecord(session[:user_id])
      @lsd_alternatives = LsdDecisionalternative.listAll(@decisionId)
      
      @actualPersonality = @lsd_personality[:id]
      @actualPersonality_dominant = @lsd_personality[:pt_dominanttype]
      @actualPersonality_alternative = @lsd_personality[:pt_alternativetype]
      
      @typedetails = {}
      @typedetails["chk_monkey"] = ["hlp_monkey_imaginative", "hlp_monkey_creative", "hlp_monkey_crafter", "hlp_monkey_performer", "hlp_monkey_composer", "hlp_monkey_independent", "hlp_monkey_inventive", "hlp_monkey_intuitive", "hlp_monkey_inspired", "hlp_monkey_productive"]
      @typedetails["chk_squirrel"] = ["hlp_squirrel_careful", "hlp_squirrel_controlled", "hlp_squirrel_conscientious", "hlp_squirrel_disciplined", "hlp_squirrel_pragmatic", "hlp_squirrel_orderly", "hlp_squirrel_cautious", "hlp_squirrel_structured", "hlp_squirrel_reliable", "hlp_squirrel_perfectionist"]
      @typedetails["chk_elephant"] = ["hlp_elephant_analytical", "hlp_elephant_methodical", "hlp_elephant_practical", "hlp_elephant_scientific", "hlp_elephant_inventor", "hlp_elephant_critical_thinker", "hlp_elephant_rational", "hlp_elephant_logical", "hlp_elephant_calculating", "hlp_elephant_consistent"]
      @typedetails["chk_lion"] = ["hlp_lion_gregarious", "hlp_lion_impulsive", "hlp_lion_competitive", "hlp_lion_assertive", "hlp_lion_shrewd", "hlp_lion_outgoing", "hlp_lion_ambitious", "hlp_lion_sociable", "hlp_lion_communicative", "hlp_lion_dominant"]
      @typedetails["chk_bear"] = ["hlp_bear_respectful", "hlp_bear_selfdirected", "hlp_bear_private", "hlp_bear_stoic", "hlp_bear_solitary", "hlp_bear_thoughtful", "hlp_bear_dependable", "hlp_bear_cooperative", "hlp_bear_solicitous", "hlp_bear_conventional"]
      @typedetails["chk_giraffe"] = ["hlp_giraffe_pleasure_seeking", "hlp_giraffe_flexible", "hlp_giraffe_adventurous", "hlp_giraffe_nonconforming", "hlp_giraffe_friendly", "hlp_giraffe_impetuous", "hlp_giraffe_impulsive", "hlp_giraffe_casual", "hlp_giraffe_unconcerned", "hlp_giraffe_relaxed"]
  
      @simonBubbleSays = "matchpersonality"    
      @jQuery = "new_lsd_decisionmatchpersonality"
  
          #verify if life profile has data for using the life match tool
      @hidden_tools = Hash.new
      LsdDecision.hidetools(@decisionId, @hidden_tools)
      
      respond_to do |format|
        format.html # new.html.erb
        format.xml  { render :xml => @lsd_decisionmatchpersonality }
      end
    else
      redirect_to edit_lsd_decisionmatchpersonality_path(session[:user_decision])
    end
    
  end

  # GET /lsd_decisionmatchpersonalities/1/edit
  def edit
    @user_login = session[:user_login]
    @decisionName = session[:user_decisionName]  
    @decisionId = session[:user_decision]
    
    @lsd_decisionmatchpersonality = LsdDecisionmatchpersonality.listAll(params[:id])
    @lsd_personality = LsdPersonalitytype.getresumerecord(session[:user_id])
    @lsd_alternatives = LsdDecisionalternative.listAll(@decisionId)
    
    @actualPersonality = @lsd_personality[:id]
    @actualPersonality_dominant = @lsd_personality[:pt_dominanttype]
    @actualPersonality_alternative = @lsd_personality[:pt_alternativetype]
    
    @typedetails = {}
    @typedetails["chk_monkey"] = ["hlp_monkey_imaginative", "hlp_monkey_creative", "hlp_monkey_crafter", "hlp_monkey_performer", "hlp_monkey_composer", "hlp_monkey_independent", "hlp_monkey_inventive", "hlp_monkey_intuitive", "hlp_monkey_inspired", "hlp_monkey_productive"]
    @typedetails["chk_squirrel"] = ["hlp_squirrel_careful", "hlp_squirrel_controlled", "hlp_squirrel_conscientious", "hlp_squirrel_disciplined", "hlp_squirrel_pragmatic", "hlp_squirrel_orderly", "hlp_squirrel_cautious", "hlp_squirrel_structured", "hlp_squirrel_reliable", "hlp_squirrel_perfectionist"]
    @typedetails["chk_elephant"] = ["hlp_elephant_analytical", "hlp_elephant_methodical", "hlp_elephant_practical", "hlp_elephant_scientific", "hlp_elephant_inventor", "hlp_elephant_critical_thinker", "hlp_elephant_rational", "hlp_elephant_logical", "hlp_elephant_calculating", "hlp_elephant_consistent"]
    @typedetails["chk_lion"] = ["hlp_lion_gregarious", "hlp_lion_impulsive", "hlp_lion_competitive", "hlp_lion_assertive", "hlp_lion_shrewd", "hlp_lion_outgoing", "hlp_lion_ambitious", "hlp_lion_sociable", "hlp_lion_communicative", "hlp_lion_dominant"]
    @typedetails["chk_bear"] = ["hlp_bear_respectful", "hlp_bear_selfdirected", "hlp_bear_private", "hlp_bear_stoic", "hlp_bear_solitary", "hlp_bear_thoughtful", "hlp_bear_dependable", "hlp_bear_cooperative", "hlp_bear_solicitous", "hlp_bear_conventional"]
    @typedetails["chk_giraffe"] = ["hlp_giraffe_pleasure_seeking", "hlp_giraffe_flexible", "hlp_giraffe_adventurous", "hlp_giraffe_nonconforming", "hlp_giraffe_friendly", "hlp_giraffe_impetuous", "hlp_giraffe_impulsive", "hlp_giraffe_casual", "hlp_giraffe_unconcerned", "hlp_giraffe_relaxed"]

    @simonBubbleSays = "matchpersonality"    
    @jQuery = "edit_lsd_decisionmatchpersonality_"+@actualPersonality.to_s

    #verify if life profile has data for using the life match tool
    @hidden_tools = Hash.new
    LsdDecision.hidetools(@decisionId, @hidden_tools)
 
  end

  # POST /lsd_decisionmatchpersonalities
  # POST /lsd_decisionmatchpersonalities.xml
  def create
    params[:lsd_decisionmatchpersonality][:lsd_decisions_id] = session[:user_decision]
    
    @temp = params[:lsd_decisionmatchpersonality][:dmp_poorfit].split(":")
    @temp.delete(params[:lsd_decisionmatchpersonality][:dmp_bestfit])
    @temp.delete(params[:lsd_decisionmatchpersonality][:dmp_goodfit])
    params[:lsd_decisionmatchpersonality][:dmp_poorfit] = @temp.join(":")
    
    @lsd_decisionmatchpersonality = LsdDecisionmatchpersonality.new(params[:lsd_decisionmatchpersonality])

    respond_to do |format|
      if @lsd_decisionmatchpersonality.save
        LsdDecisionlifematch.updateAlternativePersonalityTotal(params[:lsd_decisionmatchpersonality][:dmp_bestfit], params[:lsd_decisionmatchpersonality][:dmp_goodfit])
        session[:user_decisionNavigation][8]=1
        LsdDecision.updateSectionCreated(session[:user_decisionNavigation], session[:user_decision])                
        
        if(params[:comeback].to_s == "1")
           LsdDecision.updateComeback("'lsd_decisionmatchpersonalities'", session[:user_decision])
           format.html { redirect_to lsd_decisions_path } 
        else 
          format.html { redirect_to lsd_decisionmatchactivities_path+"/new" }
        end
      else
        format.html { redirect_to lsd_decisionmatchpersonalities_path+"/new" }
      end
    end
  end

  # PUT /lsd_decisionmatchpersonalities/1
  # PUT /lsd_decisionmatchpersonalities/1.xml
  def update
    @temp = params[:lsd_decisionmatchpersonality][:dmp_poorfit].split(":")
    @temp.delete(params[:lsd_decisionmatchpersonality][:dmp_bestfit])
    @temp.delete(params[:lsd_decisionmatchpersonality][:dmp_goodfit])
    params[:lsd_decisionmatchpersonality][:dmp_poorfit] = @temp.join(":")
    
    respond_to do |format|
      if LsdDecisionmatchpersonality.updatePersonalityMatch(params[:lsd_decisionmatchpersonality][:dmp_bestfit], params[:lsd_decisionmatchpersonality][:dmp_goodfit], params[:lsd_decisionmatchpersonality][:dmp_poorfit], session[:user_decision])
        LsdDecisionlifematch.updateAlternativePersonalityTotal_set(params[:lsd_decisionmatchpersonality][:dmp_bestfit], params[:lsd_decisionmatchpersonality][:dmp_goodfit], session[:user_decision])        
         if(params[:comeback].to_s == "1")
            LsdDecision.updateComeback("'lsd_decisionmatchpersonalities'", session[:user_decision])
            format.html { redirect_to lsd_decisions_path } 
         else 
           if(LsdDecisionmatchactivity.countrecords(session[:user_decision])>0)          
             format.html { redirect_to lsd_decisionmatchactivities_path+"/"+session[:user_decision].to_s+"/edit" }
           else
             format.html { redirect_to lsd_decisionmatchactivities_path+"/new" }
           end
        end #end save and comeback
      else
        format.html { render :action => "edit" }
        format.xml  { render :xml => @lsd_decisionmatchpersonality.errors, :status => :unprocessable_entity }
      end
    end
  end

  # DELETE /lsd_decisionmatchpersonalities/1
  # DELETE /lsd_decisionmatchpersonalities/1.xml
  def destroy
    @lsd_decisionmatchpersonality = LsdDecisionmatchpersonality.find(params[:id])
    @lsd_decisionmatchpersonality.destroy

    respond_to do |format|
      format.html { redirect_to(lsd_decisionmatchpersonalities_url) }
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
  # else
  #    flash[:checksession]=1
  #    redirect_to (check)
  # end
  #end #end controller

end
