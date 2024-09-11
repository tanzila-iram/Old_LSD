class LsdDecisionmatchsituation < ActiveRecord::Base

  # return 1 if the personality match information is created for a decision or 0 in otherwise
  def self.existrecord_fordecision(decisionid)
    res = find(:first, :conditions => [ "lsd_decisions_id = ? ", decisionid])
    res ? 1 : 0
  end
  
  # countrecords return count if the user information is created or 0 in otherwise
  def self.countrecords(decisionid)
     count_by_sql(["SELECT count(lsd_currentsituations_id) FROM lsd_decisionmatchsituations WHERE lsd_decisions_id = "+decisionid.to_s])     
  end
  
  # countrecords return count if the user information is created or 0 in otherwise
  def self.listAll(decisionid)
     res = LsdDecisionmatchsituation.find_by_sql(["SELECT * FROM lsd_decisionmatchsituations WHERE lsd_decisions_id = "+decisionid.to_s])     
     res ? res : nil
 end
 
  # countrecords return count if the user information is created or 0 in otherwise
  def self.getMatch(goal, decisionid)
     @temp = LsdDecisionmatchsituation.find_by_sql(["SELECT dms_alternativesmatch FROM lsd_decisionmatchsituations WHERE lsd_decisions_id="+decisionid.to_s+" and lsd_currentsituations_id="+goal.to_s])
     @temp[0][:dms_alternativesmatch]
  end
  
  #update the match alternatives-situation
  def self.updateSituationMatch(match, situation, decision)
    LsdDecisionmatchsituation.update_all("dms_alternativesmatch='#{match}'", "lsd_currentsituations_id=#{situation.to_s} and lsd_decisions_id=#{decision}")
  end  
  
  
end
