class TeachersController < InheritedResources::Base

  private

    def teacher_params
      params.require(:teacher).permit(:name, :address, :postcode, :contact, :email)
    end
end

