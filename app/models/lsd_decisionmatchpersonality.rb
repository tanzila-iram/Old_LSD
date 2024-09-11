class LsdDecisionmatchpersonality < ActiveRecord::Base
  
  # countrecords return count if the user information is created or 0 in otherwise
  def self.existrecord(decisionid)
    res = LsdDecisionmatchpersonality.find(:first, :conditions => [ "lsd_decisions_id = ?", decisionid])
    res ? 1 : 0
  end
  
  # return 1 if the personality match information is created for a decision or 0 in otherwise
  def self.existrecord_fordecision(decisionid)
    res = find(:first, :conditions => [ "lsd_decisions_id = ? ", decisionid])
    res ? 1 : 0
  end
 
  # countrecords return count if the user information is created or 0 in otherwise
  def self.listAll(decisionid)
    LsdDecisionmatchpersonality.find(:first, :conditions => [ "lsd_decisions_id = ?", decisionid])    
  end
 
 #update the match alternatives-goals
  def self.updatePersonalityMatch(bestfit, goodfit, poorfit, decision)
    LsdDecisionmatchpersonality.update_all("dmp_bestfit=#{bestfit}, dmp_goodfit=#{goodfit}, dmp_poorfit='#{poorfit}'", "lsd_decisions_id=#{decision}")
  end  
  
end
