class ReturnLineSerializer < ActiveModel::Serializer
  attributes :id,
             :return_id,
             :item_id,
             :item_code,
             :item_name,
             :item_barcode,
             :expected_quantity,
             :received_quantity,
             :condition,
             :disposition,
             :lot_number,
             :notes,
             :difference,
             :created_at,
             :updated_at

  belongs_to :item

  def item_code
    object.item&.item_code
  end

  def item_name
    object.item&.name
  end

  def item_barcode
    object.item&.barcode
  end

  def difference
    object.difference
  end
end
