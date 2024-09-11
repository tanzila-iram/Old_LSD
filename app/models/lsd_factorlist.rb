class LsdFactorlist < ActiveRecord::Base
  has_many :lsd_checklists_factorlists
  
  #get the check list factors
  def self.returnFactorList(locale,checklist)
    #find(:all, :select=>"lsd__factorlists.*", :order=>"`#{@locale}` ASC", :include=>[:lsd_checklists_factorlists], :conditions=>["lsd_checklists_factorlists.lsd_checklists_id=#{checklist}"])
    @res = find_by_sql("SELECT `lsd_factorlists`.`id`, `lsd_factorlists`.`lsd_factorcategories_ids`, `lsd_factorlists`.`#{locale}` FROM `lsd_factorlists`  LEFT OUTER JOIN `lsd_checklists_factorlists` ON lsd_checklists_factorlists.lsd_factorlist_id = lsd_factorlists.id WHERE (lsd_checklists_factorlists.lsd_checklists_id=#{checklist}) AND `lsd_factorlists`.`#{locale}` !='' AND lsd_factorlists.status = '1'  ORDER BY `#{locale}` ASC")
  end

  #jucachap, march 1 2010. New query, for web service get_factors
  def self.returnFactorList_ws(locale,checklist)
    @res = find_by_sql("SELECT `lsd_factorlists`.`id`, `lsd_factorlists`.`lsd_factorcategories_ids`, `lsd_factorlists`.`#{locale}` AS name FROM `lsd_factorlists`  LEFT OUTER JOIN `lsd_checklists_factorlists` ON lsd_checklists_factorlists.lsd_factorlist_id = lsd_factorlists.id WHERE (lsd_checklists_factorlists.lsd_checklists_id=#{checklist}) AND `lsd_factorlists`.`#{locale}` !='' AND lsd_factorlists.status = '1'  ORDER BY `#{locale}` ASC")
  end
  
  #factors by categories
  def self.factorHelpList(categorynamesHash, factorsIdHash, factorsNameHash, checklistcategories, help_factors, language)
    categories = get_factorcategoriesnames(checklistcategories, language)
    for category in categories do
      categorynamesHash["#{category.id}"] = category[:"#{language}"]
      factorsIdHash["#{category.id}"] = ""
      factorsNameHash["#{category.id}"] = ""
    end
    #help_factors is the checklist factors
    for factor in help_factors do
      factorcategories_ids = factor.lsd_factorcategories_ids.strip.split " "
      for category in factorcategories_ids do         
        if(!factorsIdHash["#{category}"].nil?) #because the factor could be inside other categories
          factorsIdHash["#{category}"] = factorsIdHash["#{category}"]+";"+factor.id.to_s #factor.lsd_factorcategories_ids+";"+factor.id.to_s 
          factorsNameHash["#{category}"] = factorsNameHash["#{category}"]+"_&&_"+factor[:"#{language}"] #"III_&&_"+factor[:"#{language}"]
        end
      end
    end
  end

  #get category names   
  def self.get_factorcategoriesnames(categories, language)
    @sql = "id=#{categories[0]}"
    for i in 1..categories.size-1 do
      @sql = @sql+" or id=#{categories[i]}"
    end
    @res = find_by_sql("SELECT `id`, `#{language}` FROM lsd_factorcategories WHERE #{@sql}")
  end

  #get top ten of the factors more used by simonities
  def self.get_top10factorsbydecision(checklist, locale)
    #really only find the first five
    @res2 = find_by_sql("SELECT Count(`lsd_factorlists`.`id`) AS `total`, `lsd_factorlists`.`id`, `lsd_decisionfactors`.`df_name` FROM `lsd_factorlists` Inner Join `lsd_decisionfactors` ON `lsd_factorlists`.`id` = `lsd_decisionfactors`.`lsd_decisionfactorlist_id` Inner Join `lsd_decisions` ON `lsd_decisionfactors`.`lsd_decisions_id` = `lsd_decisions`.`id` WHERE `lsd_factorlists`.`status` = '1' AND `lsd_decisions`.`lsd_checklist_id`= #{checklist} AND `lsd_decisions`.`d_language` = '#{locale}' GROUP BY `lsd_factorlists`.`id` ORDER BY `total` DESC LIMIT 5")
  end

  #get top ten of the factors more used by simonities
  def self.get_factors_iphone_ws(checklist, locale)
    @res3 = find_by_sql("SELECT Count(`lsd_factorlists`.`id`) AS `total`, `lsd_factorlists`.`id`, `lsd_decisionfactors`.`df_name` FROM `lsd_factorlists` Inner Join `lsd_decisionfactors` ON `lsd_factorlists`.`id` = `lsd_decisionfactors`.`lsd_decisionfactorlist_id` Inner Join `lsd_decisions` ON `lsd_decisionfactors`.`lsd_decisions_id` = `lsd_decisions`.`id` WHERE `lsd_factorlists`.`status` = '1' AND `lsd_decisions`.`lsd_checklist_id`= #{checklist} AND `lsd_decisions`.`d_language` = '#{locale}' GROUP BY `lsd_factorlists`.`id` ORDER BY `df_name` ASC")
  end

  def self.get_total_factors_used
    find_by_sql("SELECT DISTINCT Count(lsd_decisionfactors.df_name) AS total FROM lsd_decisionfactors")[0]
  end
  
end #end class
