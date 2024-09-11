class LsdScorefactortip < ActiveRecord::Base
  
  #retrieve all tips for decision type according to language var 
  def self.getAllCheckListTips(checklistId, locale)
    res = find_by_sql(["SELECT SFT.id, SFT.`sft_brieftip_#{locale}` as brief, SFT.`sft_tip_#{locale}` as tip FROM lsd_scorefactortips SFT WHERE SFT.lsd_checklist_id = #{checklistId}"])
    res ? res : nil
  end
  
end
