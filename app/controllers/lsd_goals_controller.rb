class LsdGoalsController < ApplicationController
  before_filter :verifyuser
  
  # GET /lsd_goals
  def index
    redirect_to "/"
  end
  
  # GET /lsd_goals/1
  def show
    redirect_to "/"
  end
  
  # GET /lsd_goals/new/helplist
  def helplist
    @user_login = session[:user_login]
    @locale = session[:locale]
    
    #returns users regitered goals. The control y by JavaScript
    @count_goals = LsdGoal.count_by_sql(["SELECT count(id) FROM lsd_goals WHERE lsd_users_id = "+session[:user_id].to_s])
  
    respond_to do |format|
      format.html # helplist.html.erb
    end
  end  

  # GET /lsd_goals/new
  def new
    #returns users regitered goals. The control y by JavaScript
    @count_goals = LsdGoal.countrecords(session[:user_id])
    if(@count_goals==0)
      @lsd_goal = LsdGoal.new
      @user_login = session[:user_login]            
      @locale = session[:locale]
      
      respond_to do |format|
        format.html # new.html.erb
      end
    else
      redirect_to lsd_goals_path + "/#{session[:user_id]}/edit"
    end #end if    
  end

  # GET /lsd_goals/1/edit
  def edit
    @lsd_goal = LsdGoal.getresumerecord(session[:user_id])
    @user_id = session[:user_id]
    @user_login = session[:user_login]
    @locale = session[:locale]

    @back_url = lsd_lifeprofiles_path + "/show"

  end

  # POST /lsd_goals
  def create
    params[:lsd_goal][:lsd_users_id] = session[:user_id]
    params[:lsd_goal][:g_importance] = (params[:g_importance].nil?)?1:params[:g_importance]
    @lsd_goal = LsdGoal.new(params[:lsd_goal])    
    if(params[:new_from_edit].nil?)
      if params[:user_goal2].strip != ""  #nil?
        params[:lsd_goal][:g_goals] = params[:user_goal2]
        params[:lsd_goal][:g_goalprogress] = params[:user_goal_progress2]
        params[:lsd_goal][:g_importance] = 2
        @lsd_goal2 = LsdGoal.new(params[:lsd_goal])
      end
      if params[:user_goal3].strip != ""  #!params[:user_goal3].nil?
        params[:lsd_goal][:g_goals] = params[:user_goal3]
        params[:lsd_goal][:g_goalprogress] = params[:user_goal_progress3]
        params[:lsd_goal][:g_importance] = 3
        @lsd_goal3 = LsdGoal.new(params[:lsd_goal])
      end
      if params[:user_goal4].strip != ""  
        params[:lsd_goal][:g_goals] = params[:user_goal4]
        params[:lsd_goal][:g_goalprogress] = params[:user_goal_progress4]
        params[:lsd_goal][:g_importance] = 4
        @lsd_goal4 = LsdGoal.new(params[:lsd_goal])
      end
      if params[:user_goal5].strip != ""  
        params[:lsd_goal][:g_goals] = params[:user_goal5]
        params[:lsd_goal][:g_goalprogress] = params[:user_goal_progress5]
        params[:lsd_goal][:g_importance] = 5
        @lsd_goal5 = LsdGoal.new(params[:lsd_goal])
      end
      if params[:user_goal6].strip != ""  
        params[:lsd_goal][:g_goals] = params[:user_goal6]
        params[:lsd_goal][:g_goalprogress] = params[:user_goal_progress6]
        params[:lsd_goal][:g_importance] = 6
        @lsd_goal6 = LsdGoal.new(params[:lsd_goal])
      end
    end #end if new from edit
    
    respond_to do |format|
      if @lsd_goal.save 
        if(params[:new_from_edit].nil?)
          if params[:user_goal2].strip != "" 
            @lsd_goal2.save
          end #end save goal 2   
          if params[:user_goal3].strip != "" 
            @lsd_goal3.save 
          end #end save goal 3        
          if params[:user_goal4].strip != "" 
            @lsd_goal4.save 
          end #end save goal 4       
          if params[:user_goal5].strip != "" 
            @lsd_goal5.save 
          end #end save goal 5
          if params[:user_goal6].strip != "" 
            @lsd_goal6.save 
          end #end save goal 6
         
          if(params[:comeback].to_s == "1")            
            LsdUser.updateComeback("'lsd_goals'", session[:user_id])
            format.html { redirect_to lsd_decisions_path } 
          else
            format.html { redirect_to lsd_currentsituations_path+"/new" } 
          end #end if comeback
      else
          format.html { redirect_to lsd_goals_path+"/"+session[:user_id].to_s+"/edit" } 
        end#end if from edit
      else
        format.html { render :action => "new" }
      end
    end
  end

  # PUT /lsd_goals/1
  def update
    @actual_goals = params[:actual_goals].split "|" #_|id|id|...
    @actual_goals.delete(@actual_goals[0])
    #update the actual goals ids
    for goal in @actual_goals do
      @lsd_goal = LsdGoal.find(goal)
      if(params[:"lsd_goal_#{goal}"].strip == "" )      
          @lsd_goal.destroy
          LsdDecision.closeDecision(session[:user_id])
      else
        @lsd_goal.g_goals = params[:"lsd_goal_#{goal}"]
        @lsd_goal.g_goalprogress = params[:"user_goal_progress_#{goal}"]
        @lsd_goal.save!
      end
    end
    #create new goals
    for i in (@actual_goals.size+1)..6 do
      if(params[:"new_lsd_goal_#{i}"].strip != "" )
        @lsd_g = LsdGoal.new(params[:lsd_goal])
        @lsd_g.lsd_users_id = session[:user_id]
        @lsd_g.g_goals = params[:"new_lsd_goal_#{i}"]
        @lsd_g.g_goalprogress = params[:"new_user_goal_progress_#{i}"]
        @lsd_g.g_importance = i
        @lsd_g.save
     end
    end
    
    LsdDecision.closeDecision(session[:user_id])
    
    if(params[:comeback].to_s == "1")
      LsdUser.updateComeback("'lsd_goals'", session[:user_id])
      redirect_to lsd_decisions_path 
    else
      LsdUser.updateComeback("'lsd_lifeprofiles'", session[:user_id])
      redirect_to lsd_lifeprofiles_path+"/show" 
    end    
  end

  # DELETE /lsd_goals/1
  def destroy
    @lsd_goal = LsdGoal.find(params[:id])
    @lsd_goal.destroy
    LsdDecision.closeDecision(session[:user_id])

    respond_to do |format|
      format.html { redirect_to lsd_goals_path+"/"+session[:user_id].to_s+"/edit" } 
    end
  end
  

  #---------------------------------------------------------------------------------------------------------------------------    
  #private
  #verify if the user session exist. If nor go to home
  #def verifyuser
  #  check = LsdUser.checkSession(session[:user_id], (t 'Emailer.simonURL'))
  # if( check == 0)
  #    ""
  #  else
  #    flash[:checksession]=1
  #    redirect_to (check)
  #  end
  #end #end controller

  
end
