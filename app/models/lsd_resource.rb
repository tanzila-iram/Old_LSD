class LsdResource < ActiveRecord::Base

  #retrieve all checklist resources
  def self.listAll(checklist_id)
    res = find_by_sql(["SELECT name, resource, sponsor FROM lsd_resources WHERE lsd_checklists_id = #{checklist_id} "])
    res ? res : nil
  end #end
  
  #retrieve all resources by checklist
  def self.listAllResourcesByChecklist(locale)
    #res = find_by_sql(["SELECT R.resource, R.sponsor, R.lsd_checklists_id, R.name, CLT.`#{locale}` as checklist FROM lsd_resources R, lsd_checklisttranslations CLT WHERE R.lsd_checklists_id = CLT.id ORDER BY R.lsd_checklists_id"])
    res = find_by_sql(["( SELECT lsd_resourcecommissions.resource, lsd_resourcecommissions.id AS sponsor, lsd_resourcecommissions.lsd_checklists_id, lsd_resourcecommissions.name, lsd_checklisttranslations.`#{locale}` AS checklist FROM lsd_resourcecommissions, lsd_checklisttranslations WHERE lsd_resourcecommissions.lsd_checklists_id =  lsd_checklisttranslations.id) UNION (SELECT R.resource, R.sponsor, R.lsd_checklists_id, R.name, CLT.`#{locale}` as checklist FROM lsd_resources R, lsd_checklisttranslations CLT WHERE R.lsd_checklists_id = CLT.id) ORDER BY lsd_checklists_id"])
    res ? res : nil
  end #end

  def self.listAllFunResources
    res = find_by_sql(["SELECT lsd_resourcesfunies.resource, lsd_resourcesfunies.sponsor, lsd_resourcesfunies.name FROM lsd_resourcesfunies"])
    res ? res : nil
  end

  def self.listAllCommissionResources(check)
    res = find_by_sql(["SELECT lsd_resourcecommissions.id, lsd_resourcecommissions.resource, lsd_resourcecommissions.name FROM lsd_resourcecommissions WHERE lsd_resourcecommissions.lsd_checklists_id = #{check} ORDER BY lsd_resourcecommissions.name ASC"])
    res ? res : nil
  end
  
end
