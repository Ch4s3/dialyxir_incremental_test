defmodule DialyxirIncrementalTest.ProblematicModule do
  @moduledoc """
  A module with intentional dialyzer errors for testing incremental mode.
  """

  @spec add_numbers(integer(), integer()) :: integer()
  def add_numbers(a, b) do
    # This will cause a dialyzer error - returning string instead of integer
    "result: #{a + b}"
  end

  @spec divide_numbers(number(), number()) :: number()
  def divide_numbers(a, b) do
    # This will cause a dialyzer error - no local return due to division by zero
    a / b
  end

  @spec process_list(list()) :: list()
  def process_list(items) do
    # This will cause a dialyzer error - pattern match will fail
    case items do
      [head | tail] -> [head * 2 | tail]
      [] -> []
      # Missing case for non-list input
    end
  end

  @spec get_user_name(map()) :: String.t()
  def get_user_name(user) do
    # This will cause a dialyzer error - accessing non-existent key
    user[:name]
  end

  @spec calculate_age(Date.t()) :: integer()
  def calculate_age(birth_date) do
    # This will cause a dialyzer error - wrong return type
    Date.diff(Date.utc_today(), birth_date)
  end

  @spec safe_divide(number(), number()) :: {:ok, number()} | {:error, String.t()}
  def safe_divide(a, b) do
    # This will cause a dialyzer error - missing error case
    if b != 0 do
      {:ok, a / b}
    end
    # Missing else clause for error case
  end
end
# Small change for incremental test
