class TypePdf < Prawn::Document
	 

def initialize(type, view)
    super(top_margin: 50)
    @type = type
    @view = view
    text "#{APP_CONFIG['name']}", size: 30, style: :bold
    text "#{APP_CONFIG['address']}, #{APP_CONFIG['postcode']} | #{APP_CONFIG['tel']} | #{APP_CONFIG['fromemail']}", size: 10, style: :bold
    move_down 20
    text  "STUDENT LIST TYPE ##{@type.name}", size: 20, style: :bold
    move_down 20
    student_list
  end


def student_list

  table student_rows, :cell_style => { :size => 10 }, :column_widths => { 0 => 100, 1 => 100, 2 => 80} do
    row(0).font_style = :bold
    self.row_colors = ["DDDDDD", "FFFFFF"]
    self.header = true
end
end

def student_rows
    [["First Name", "Last Name", "Classroom", "Parent Name", "Mobile", "outstanding fee"]] +
    @type.students.order('last_name ASC').map do |s|
        [s.first_name, s.last_name, s.levels.first.try(:name), s.parent.try(:name), s.parent.try(:mobile), s.outstanding_fee]
    end
end

end