class LsdDecisionpointofview < ActiveRecord::Base
  
  # return 1 if the point of view information is created for an alternative or 0 in otherwise
  def self.existrecord(decisionid,alternative)
    res = LsdDecisionpointofview.find(:first, :conditions => [ "lsd_decisions_id = ? AND lsd_decisionalternatives_id = ? ", decisionid, alternative])
    res ? 1 : 0
  end
 
  #count match records
   def self.countrecords(decisionid)
     LsdDecisionpointofview.count_by_sql(["SELECT count(lsd_decisionalternatives_id) FROM lsd_decisionpointofviews WHERE lsd_decisions_id = "+decisionid.to_s])
   end  

 #retrieve all decision records   
   def self.listAll(decisionid)
     res = LsdDecisionpointofview.find_by_sql(["SELECT * FROM lsd_decisionpointofviews WHERE lsd_decisions_id = "+decisionid.to_s]) 
     res ? res : nil
   end
  
 #update the match alternatives-goals
  def self.updatePointofviewMatch(match, total, alternative)
    LsdDecisionpointofview.update_all("dpv_match='#{match}', dpv_total=#{total}", "lsd_decisionalternatives_id=#{alternative}")
  end  
  
end
