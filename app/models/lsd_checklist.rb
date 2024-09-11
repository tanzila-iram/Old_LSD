class LsdChecklist < ActiveRecord::Base

  #retrieve all checklist
  def self.listAll(locale)
    res = find_by_sql(["SELECT CL.id, CL.category_key, CL.grydz_script, CLT.`#{locale}` as locale, CLT.`desc_#{locale}` as description FROM lsd_checklists CL, lsd_checklisttranslations CLT WHERE CL.id = CLT.id and CL.state = '1' and CLT.`#{locale}` != '' ORDER BY CL.category_key, CLT.`#{locale}` "])
    res ? res : nil
  end #end

  #factor has alternative list
  def self.has_alternative(checklist_id)
    res = find_by_sql(["SELECT alternatives FROM lsd_checklists WHERE id = #{checklist_id} LIMIT 1"])    
    res[0].alternatives
  end #end
  
  #internet links
  def self.has_resources(checklist_id)
    res = find_by_sql(["SELECT resources FROM lsd_checklists WHERE id = #{checklist_id} LIMIT 1"])    
    res ? res : nil
  end #end
  
  #factor has alternative list
  def self.factorcategories(checklist_id)
    res = find_by_sql(["SELECT factorcategories FROM lsd_checklists WHERE id = #{checklist_id} LIMIT 1"])    
    res[0].factorcategories
  end #end

  def self.wiki(checklist_id, locale)
    res = find_by_sql(["SELECT CLT.`wiki_#{locale}` as locale FROM lsd_checklisttranslations AS CLT Inner Join lsd_checklists AS CL ON CLT.id = CL.id WHERE CL.id = #{checklist_id} LIMIT 1"])
    res ? res[0].locale : nil
  end #end

  def self.google(checklist_id, locale)
    res = find_by_sql(["SELECT CLT.`google_#{locale}` as locale FROM lsd_checklisttranslations AS CLT Inner Join lsd_checklists AS CL ON CLT.id = CL.id WHERE CL.id = #{checklist_id} LIMIT 1"])
    res ? res[0].locale : nil
  end

#************HOME PAGE************
  #retrieve checklist
  def self.newChecklists(locale)
    res = find_by_sql(["SELECT CL.id, CLT.`#{locale}` as name FROM lsd_checklists CL, lsd_checklisttranslations CLT WHERE CL.flag = 1 and CL.id = CLT.id ORDER BY CLT.`#{locale}` "])
    res ? res : nil
  end #end
end
