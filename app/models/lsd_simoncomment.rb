class LsdSimoncomment < ActiveRecord::Base

  #retrieve all checklist resources
  #def self.listAll(checklist_id)
  #  res = find_by_sql(["SELECT resource, sponsor FROM lsd_resources WHERE lsd_checklists_id = #{checklist_id} "])
  #  res ? res : nil
  #end #end
  
  #retrieve all resources by checklist
  #def self.listAllResourcesByChecklist(locale)
  #  res = find_by_sql(["SELECT R.resource, R.sponsor, R.lsd_checklists_id, R.name, CLT.`#{locale}` as checklist FROM lsd_resources R, lsd_checklisttranslations CLT WHERE R.lsd_checklists_id = CLT.id ORDER BY R.lsd_checklists_id"])
  #  res ? res : nil
  #end #end

  #def self.listAllFunResources
  #  res = find_by_sql(["SELECT lsd_resourcesfunies.resource, lsd_resourcesfunies.sponsor, lsd_resourcesfunies.name FROM lsd_resourcesfunies"])
  #  res ? res : nil
  #end
  
end
