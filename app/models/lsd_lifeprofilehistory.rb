class LsdLifeprofilehistory < ActiveRecord::Base
  # admin the table las_lifeprofilehistoties.
  # The table contains the goals, current situations, activities and decision style at
  # decision creation moment 

  serialize :goals
  serialize :currentsituations
  serialize :activities
  
  def self.createHistory(userid, decisionid)
    @goals = LsdGoal.listAll(userid)
    @currentsituation = LsdCurrentsituation.listAll(userid)
    @activities = LsdFavoriteactivity.listAll(userid)
    @personalitytype = LsdPersonalitytype.getpersonalitytype(userid)
    
    history = LsdLifeprofilehistory.new
    
    history.lsd_decisions_id = decisionid
    history.goals = @goals.nil? ? "" : @goals
    history.currentsituations = @currentsituation.nil? ? "" : @currentsituation
    history.activities = @activities.nil? ? "" : @activities
    history.personalitytype = @personalitytype

    #totals
    history.total_goals = @goals.size
    history.total_currentsituations = @currentsituation.size
    history.total_activities = @activities.size
    
    history.save
  end
  
  def self.updateHistory(userid, decisionid, params)
    @goals = LsdGoal.listAll(userid)
    @currentsituation = LsdCurrentsituation.listAll(userid)
    @activities = LsdFavoriteactivity.listAll(userid)
    @personalitytype = LsdPersonalitytype.getpersonalitytype(userid)
    
    @history = LsdLifeprofilehistory.find_by_lsd_decisions_id(decisionid)  #(:first, "lsd_decisions_id=#{decisionid}")
    
    @history.goals = @goals
    @history.currentsituations = @currentsituation
    @history.activities = @activities
    @history.personalitytype = @personalitytype
    
    #totals
    @history.total_goals = @goals.size
    @history.total_currentsituations = @currentsituation.size
    @history.total_activities = @activities.size
    
    @history.update_attributes(params[:history])   
  end
  
  def self.getdecisionHistory(decisionid)
    find(:first, :conditions => "lsd_decisions_id=#{decisionid}" )
  end
 
end #end class
