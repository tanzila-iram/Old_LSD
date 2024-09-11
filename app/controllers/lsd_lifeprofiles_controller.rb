class LsdLifeprofilesController < ApplicationController
  before_filter :verifyuser  
  
  # GET /lsd_lifeprofiles
  def index        
    @user_login = session[:user_login]
    @locale = session[:locale]
  
    @next_url = lsd_goals_path+"/new"
    @back_url = new_lsd_userprofile_path
    
    @help = "lifeprofile"
    
  end

  # GET /lsd_lifeprofiles/1
  def show        
    @user_login = session[:user_login]
    @user_id = session[:user_id]
    @locale = session[:locale]
    @user_public_name = session[:user_publicname]
    @help = "lifeprofile_summary"
    
    #urls for back and next navegation    
    @next_url = lsd_decisions_path
    @back_url = lsd_decisionstyles_path + "/show"
    
    @g = LsdGoal.getresumerecord(@user_id)
    @cs = LsdCurrentsituation.getresumerecord(@user_id)
    @pt = LsdPersonalitytype.getresumerecord(@user_id)
    @fa = LsdFavoriteactivity.getresumerecord(@user_id)
    @ds = LsdDecisionstyle.getresumerecord(@user_id)    
    
    if(@g.empty?)
      @goals_link = new_lsd_goal_path
      @back_url = new_lsd_goal_path
    else
      @goals_link = edit_lsd_goal_path(@user_id)
    end
    
    if(@cs.empty?)
      @situation_link = new_lsd_currentsituation_path
      @back_url = new_lsd_currentsituation_path
    else    
      @situation_link = edit_lsd_currentsituation_path(@user_id)
    end
    
    if(@pt.nil?)
    params[:pt] = @pt.to_s
      @personality_link = new_lsd_personalitytype_path
      @back_url = new_lsd_personalitytype_path
    else
      if(@pt.pt_tieparams.to_s != "foo" )
        @personality_link = lsd_personalitytypes_path + "/new/tiebreak"
        @back_url = lsd_personalitytypes_path + "/new/tiebreak"
      else        
        @actualPersonality_dominant = @pt.pt_dominanttype
        @actualPersonality_alternative = @pt.pt_alternativetype
        @typedetails = {}
        @typedetails["chk_monkey"] = ["hlp_monkey_imaginative", "hlp_monkey_creative", "hlp_monkey_crafter", "hlp_monkey_performer", "hlp_monkey_composer", "hlp_monkey_independent", "hlp_monkey_inventive", "hlp_monkey_intuitive", "hlp_monkey_inspired", "hlp_monkey_productive"]
        @typedetails["chk_squirrel"] = ["hlp_squirrel_careful", "hlp_squirrel_controlled", "hlp_squirrel_conscientious", "hlp_squirrel_disciplined", "hlp_squirrel_pragmatic", "hlp_squirrel_orderly", "hlp_squirrel_cautious", "hlp_squirrel_structured", "hlp_squirrel_reliable", "hlp_squirrel_perfectionist"]
        @typedetails["chk_elephant"] = ["hlp_elephant_analytical", "hlp_elephant_methodical", "hlp_elephant_practical", "hlp_elephant_scientific", "hlp_elephant_inventor", "hlp_elephant_critical_thinker", "hlp_elephant_rational", "hlp_elephant_logical", "hlp_elephant_calculating", "hlp_elephant_consistent"]
        @typedetails["chk_lion"] = ["hlp_lion_gregarious", "hlp_lion_impulsive", "hlp_lion_competitive", "hlp_lion_assertive", "hlp_lion_shrewd", "hlp_lion_outgoing", "hlp_lion_ambitious", "hlp_lion_sociable", "hlp_lion_communicative", "hlp_lion_dominant"]
        @typedetails["chk_bear"] = ["hlp_bear_respectful", "hlp_bear_selfdirected", "hlp_bear_private", "hlp_bear_stoic", "hlp_bear_solitary", "hlp_bear_thoughtful", "hlp_bear_dependable", "hlp_bear_cooperative", "hlp_bear_solicitous", "hlp_bear_conventional"]
        @typedetails["chk_giraffe"] = ["hlp_giraffe_pleasure_seeking", "hlp_giraffe_flexible", "hlp_giraffe_adventurous", "hlp_giraffe_nonconforming", "hlp_giraffe_friendly", "hlp_giraffe_impetuous", "hlp_giraffe_impulsive", "hlp_giraffe_casual", "hlp_giraffe_unconcerned", "hlp_giraffe_relaxed"]
        @personality_link = edit_lsd_personalitytype_path(@user_id)
      end
    end
    
    if(@fa.empty?)
      @activities_link = new_lsd_favoriteactivity_path
      @back_url = new_lsd_favoriteactivity_path
    else
      @activities_link = edit_lsd_favoriteactivity_path(@user_id)
    end
    
    if(@ds.nil?)
      @decisionstyle_link = new_lsd_decisionstyle_path
    else
      @decisionstyle_link =  edit_lsd_decisionstyle_path(@user_id)
    end        
    
    @sendEmailOk = flash[:emailok].nil? ? 0 : 1
    
    respond_to do |format|
      format.html # show.html.erb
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