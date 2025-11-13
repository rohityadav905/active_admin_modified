class ParentsController < ApplicationController
  before_action :set_parent, only: [:show, :edit, :update, :destroy]

  def get_student_reports
    @students = []
    @level_students = []
    if params[:classromm_id].present?
      @month = params[:month].to_i
      @year = params[:year].to_i
      student = Student.where(id: params[:student_id])
      level = Level.find_by(id: params[:classromm_id])
      @level = level
      
      @students = if level.present? && student.present?        
        level.students.where(id: params[:student_id])
      elsif level.present?
        level.students
      elsif student.present?
        [student]
      else
        Student.all
      end
      @level_students = level.students if level.present?
    end
    @students = filter_students
    @level = level
    respond_to do |format|
      format.js
    end
  end

 def get_student_yearly_reports
    @students = []
    @level_students = []
    if params[:classromm_id].present?
      #@month = params[:month].to_i
      @year = params[:year].to_i
      student = Student.where(id: params[:student_id])
      level = Level.find_by(id: params[:classromm_id])
      @level = level
      
      @students = if level.present? && student.present?        
        level.students.where(id: params[:student_id])
      elsif level.present?
        level.students
      elsif student.present?
        [student]
      else
        Student.all
      end
      @level_students = level.students if level.present?
    end
    @students = filter_students
    @level = @level
    respond_to do |format|
      format.js
    end 
 end

  def get_level_reports
    @levels = []
    @student_levels = []
    if params[:student_id].present?
      @month = params[:month].to_i
      @year = params[:year].to_i

      student = Student.find_by(id: params[:student_id])
      
      level = Level.find_by(id: params[:classromm_id])
      @student = student

      @levels = if level.present? && student.present?
        student.levels.where(id: params[:classromm_id])
      elsif student.present?
        student.levels
      elsif level.present?
        [level]
      else
        Level.all
      end
      @student_levels = student.levels if student.present?
    end
    respond_to do |format|
      format.js
    end
  end

  def check_parent_number
    @available = Parent.pluck(:mobile).include?(params[:mobile_number])
    respond_to do |format|
      format.js
    end
  end 

  def get_level_yearly_reports
    @levels = []
    @student_levels = []
    if params[:student_id].present?
      # @month = params[:month].to_i
      @year = params[:year].to_i
      student = Student.find_by(id: params[:student_id])
      level = Level.find_by(id: params[:classromm_id])
      @student = student
      @new_level = level
      @levels = if level.present? && student.present?
        student.levels.where(id: params[:classromm_id])
      elsif student.present?
        student.levels
      elsif level.present?
        [level]
      else
        Level.all
      end
      @student_levels = student.levels if student.present?
      @new_level
    end
    respond_to do |format|
      format.js
    end
  end  


  # GET /parents
  # GET /parents.json
  def index
    @parents = Parent.all
  end

  # GET /parents/1
  # GET /parents/1.json
  def show
  end

  # GET /parents/new
  def new
    @parent = Parent.new
    @parent.students.build
  end

  # GET /parents/1/edit
  def edit
  end

  # POST /parents
  # POST /parents.json
  def create
    @parent = Parent.new(parent_params)

    respond_to do |format|
      if @parent.save
        
        format.html { redirect_to @parent, notice: 'Parent was successfully created.' }
        format.json { render :show, status: :created, location: @parent }
      else
        format.html { render :new }
        format.json { render json: @parent.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /parents/1
  # PATCH/PUT /parents/1.json
  def update
    respond_to do |format|
      if @parent.update(parent_params)
# ParentMailer.reminder_email(@parent).deliver_now
        format.html { redirect_to @parent, notice: 'Parent was successfully updated.' }
        format.json { render :show, status: :ok, location: @parent }
      else
        format.html { render :edit }
        format.json { render json: @parent.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /parents/1
  # DELETE /parents/1.json
  def destroy
    @parent.destroy
    respond_to do |format|
      format.html { redirect_to parents_url, notice: 'Parent was successfully destroyed.' }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_parent
      @parent = Parent.find(params[:id])
    end

    # Never trust parameters from the scary internet, only allow the white list through.
    def parent_params
      params.require(:parent).permit(:name, :address, :postcode, :home_phone, :mobile, :email, :relationship, students_attributes: [:first_name, :last_name, :dob, :address, :gender, :status, :postcode, :start_date, :end_date, :_destroy,])
    end

    def filter_students
      if current_user.role.eql?("Supervisor")
        @students.where(type_id: current_user.type_id)
      else
        @students
      end
    end
end
