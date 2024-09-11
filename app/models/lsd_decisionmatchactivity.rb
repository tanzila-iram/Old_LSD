class LsdDecisionmatchactivity < ActiveRecord::Base
  
  # return 1 if the activity match information is created for an alternative or 0 in otherwise
  def self.existrecord(decisionid,alternative)
    res = LsdDecisionmatchactivity.find(:first, :conditions => [ "lsd_decisions_id = ? AND lsd_decisionalternatives_id = ? ", decisionid, alternative])
    res ? 1 : 0
  end
  
  # return 1 if the activity match information is created for a decision or 0 in otherwise
  def self.existrecord_fordecision(decisionid)
    res = find(:first, :conditions => [ "lsd_decisions_id = ? ", decisionid])
    res ? 1 : 0
  end
  
  # countrecords return count if the user information is created or 0 in otherwise
  def self.countrecords(decisionid)
     count_by_sql(["SELECT count(lsd_decisionalternatives_id) FROM lsd_decisionmatchactivities WHERE lsd_decisions_id = "+decisionid.to_s])     
  end
  
  # countrecords return count if the user information is created or 0 in otherwise
  def self.listAll(decisionid)
    LsdDecisionmatchactivity.find(:all, :conditions => [ "lsd_decisions_id = ?", decisionid])
  end
 
 #update the match alternatives-goals
  def self.updateActivitiesMatch(match, alternative)
    LsdDecisionmatchactivity.update_all("dma_activities='#{match}'", "lsd_decisionalternatives_id=#{alternative}")
  end  
  
end
