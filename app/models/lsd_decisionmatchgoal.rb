class LsdDecisionmatchgoal < ActiveRecord::Base
  
  # return 1 if the goals match information is created for a decision or 0 in otherwise
  def self.existrecord_fordecision(decisionid)
    res = find(:first, :conditions => [ "lsd_decisions_id = ? ", decisionid])
    res ? 1 : 0
  end
  
  # countrecords return count if the user information is created or 0 in otherwise
  def self.countrecords(decisionid)
     count_by_sql(["SELECT count(lsd_goals_id) FROM lsd_decisionmatchgoals WHERE lsd_decisions_id = "+decisionid.to_s])     
  end
 
  # countrecords return count if the user information is created or 0 in otherwise
  def self.listAll(decisionid)
     res = LsdDecisionmatchgoal.find_by_sql(["SELECT * FROM lsd_decisionmatchgoals WHERE lsd_decisions_id = "+decisionid.to_s])     
     res ? res : nil
 end
 
 # countrecords return count if the user information is created or 0 in otherwise
  def self.getMatch(goal, decisionid)
     @temp = LsdDecisionmatchgoal.find_by_sql(["SELECT dmg_alternativesmatch FROM lsd_decisionmatchgoals WHERE lsd_decisions_id="+decisionid.to_s+" and lsd_goals_id="+goal.to_s])
     @temp[0][:dmg_alternativesmatch]
  end
 
 #update the match alternatives-goals
  def self.updateGoalMatch(match, goal, decision)
    LsdDecisionmatchgoal.update_all("dmg_alternativesmatch='#{match}'", "lsd_goals_id=#{goal.to_s} and lsd_decisions_id=#{decision}")
  end  
  
 
end
