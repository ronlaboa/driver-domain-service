class Api::V1::DriversController < ApplicationController
  before_action :set_driver, only: [:show, :update, :destroy]

  def index
    render json: Driver.all.map { |driver| driver_as_json(driver) }
  end

  def show
    render json: driver_as_json(@driver)
  end

  def create
    driver = Driver.new(driver_params)
    if driver.save
      render json: driver_as_json(driver), status: :created
    else
      render json: driver.errors, status: :unprocessable_entity
    end
  end

  def update
    if @driver.update(driver_params)
      render json: driver_as_json(@driver)
    else
      render json: @driver.errors, status: :unprocessable_entity
    end
  end

  def destroy
    @driver.destroy
    head :no_content
  end

  private

  def set_driver
    @driver = Driver.find_by!(driving_licence_number: params[:driving_licence_number])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Driver not found" }, status: :not_found
  end

  def driver_params
    params.require(:driver).permit(:driving_licence_number, :first_names, :last_name, :date_of_birth, :driving_licence_type)
  end

  def driver_as_json(driver)
    {
      driving_licence_number: driver.driving_licence_number,
      first_names: driver.first_names,
      last_name: driver.last_name,
      date_of_birth: driver.date_of_birth,
      driving_licence_type: driver.driving_licence_type
    }
  end
end
