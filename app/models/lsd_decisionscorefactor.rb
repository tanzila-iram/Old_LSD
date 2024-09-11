class LsdDecisionscorefactor < ActiveRecord::Base
  
  # countrecords return count if the user information is created or 0 in otherwise
  def self.countrecords(decisionid)
     count_by_sql(["SELECT count(lsd_decisionalternatives_id) FROM lsd_decisionscorefactors WHERE lsd_decisions_id = "+decisionid.to_s])     
  end
  
  # exist record return 1 if EXIST 0 in otherwise
  def self.existrecord(decisionid)
     count_by_sql(["SELECT count(lsd_decisionalternatives_id) FROM lsd_decisionscorefactors WHERE lsd_decisions_id = "+decisionid.to_s+" LIMIT 1"])
  end
  
  def self.listAll(decisionid)
    res = find_by_sql(["SELECT * FROM lsd_decisionscorefactors WHERE lsd_decisions_id = "+decisionid.to_s]) 
    res ? res : nil
  end  
  
  #countrecords return count if the user information is created or 0 in otherwise
  def self.getMatch(alternative, decisionid)
     temp = find_by_sql(["SELECT dsf_factorscores FROM lsd_decisionscorefactors WHERE lsd_decisions_id="+decisionid.to_s+" and lsd_decisionalternatives_id="+alternative.to_s])
     puts temp.inspect
     temp.empty? ? 0 : temp[0][:dsf_factorscores]
  end
  
  #update the total for personality match
  def self.updateFactorsScores(total, match, alternative)
    update_all("dsf_factorscores='"+"#{match}"+"', dsf_total=#{total}", "lsd_decisionalternatives_id=#{alternative}")
  end  
  
  
  #update the total for personality match
  def self.resetFactorsScores(decision)
    update_all("dsf_factorscores='', dsf_total=#{0}", "lsd_decisions_id=#{decision}")
  end  
  
  def self.validateURI(url)
    reg = /(^$)|(^(http|https):\/\/[a-z0-9]+([\-\.]{1}[a-z0-9]+)*\.[a-z]{2,5}(([0-9]{1,5})?\/.*)?$)/ix
    reg =~ url
  end
  
  
end
