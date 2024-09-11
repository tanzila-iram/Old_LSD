class LsdDecisionlifematch < ActiveRecord::Base
  
#  belongs_to :lsd_decisionalternative
  
  #update the total for goal alternative when creating the match
  def self.updateAlternativeGoalTotal(alternative, value)
    update_all("dlm_goals_total = dlm_goals_total+#{value}", "lsd_decisionalternative_id=#{alternative}")
  end
  
   #update the total for goal alternative when update the match
  def self.updateAlternativeGoalTotal_set(alternative, value)
    update_all("dlm_goals_total = dlm_goals_total-#{value}", "lsd_decisionalternative_id=#{alternative}")
  end
  
  #update the total for situations alternative when creating the match
  def self.updateAlternativeSituationTotal(alternative, value)
    update_all("dlm_situation_total = dlm_situation_total+#{value}", "lsd_decisionalternative_id=#{alternative}")
  end
  
  #update the total for situations alternative when update the match
  def self.updateAlternativeSituationTotal_set(alternative, value)
    update_all("dlm_situation_total = dlm_situation_total-#{value}", "lsd_decisionalternative_id=#{alternative}")
  end  

  #update the total for personality match when creating match
  def self.updateAlternativePersonalityTotal(alternativeBest, alternativeGood, bestTotal=3, goodTotal=2)
    update_all("dlm_personality_total = #{bestTotal}", "lsd_decisionalternative_id=#{alternativeBest}")
    update_all("dlm_personality_total = #{goodTotal}", "lsd_decisionalternative_id=#{alternativeGood}")
  end

  #update the total for personality match when update match
  def self.updateAlternativePersonalityTotal_set(alternativeBest, alternativeGood, decisionid, bestTotal=3, goodTotal=2)
    update_all("dlm_personality_total = 0", "lsd_decisions_id=#{decisionid}")
    update_all("dlm_personality_total = #{bestTotal}", "lsd_decisionalternative_id=#{alternativeBest}")
    update_all("dlm_personality_total = #{goodTotal}", "lsd_decisionalternative_id=#{alternativeGood}")
  end

  #update the total for activities total
  def self.updateAlternativeActivityTotal(alternative, total)
    update_all('dlm_activities_total= '+total.to_s, 'lsd_decisionalternative_id='+alternative.to_s)
  end
  
  def self.listAll(decisionid)
    res = find_by_sql(["SELECT * FROM lsd_decisionlifematches WHERE lsd_decisions_id = "+decisionid.to_s]) 
    res ? res : nil
  end  

end
