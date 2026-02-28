defmodule AxionInterpreter.MemoFromSourceGenerator do
  @moduledoc """
  This module provides macros to generate memoized functions for reading JSON files and environment variables.

  ## Macros

    * `defmemo_from_json/4` - Defines a memoized function that reads and decodes a JSON file from the specified path.
    * `defmemo_from_env/3` - Defines a memoized function that reads a value from the application environment.

  ## Examples

  ### Using `defmemo_from_json`

      defmodule MyModule do
        require AxionInterpreter.MemoFromSourceGenerator
        import AxionInterpreter.MemoFromSourceGenerator

        defmemo_from_json(:my_function, "path/to/file", "data.json")

        # The generated function can be called as:
        # MyModule.my_function()
      end

  ### Using `defmemo_from_env`

      defmodule MyModule do
        require AxionInterpreter.MemoFromSourceGenerator
        import AxionInterpreter.MemoFromSourceGenerator

        defmemo_from_env(:my_function, :my_app, :my_env_key)

        # The generated function can be called as:
        # MyModule.my_function()
      end
  """

  defmacro defmemo_from_json(function_name, file_path, json_file, app_name \\ :axion_interpreter) do
    quote do
      @spec unquote(function_name)() :: {:ok, map()} | {:error, String.t()}
      defmemo unquote(function_name)() do
        res =
          Path.join([:code.priv_dir(unquote(app_name)), unquote(file_path), unquote(json_file)])
          |> File.read!()
          |> Jason.decode!()

        {:ok, res}
      rescue
        IOError ->
          {:error, "File #{unquote(json_file)} could not be read"}

        Jason.DecodeError ->
          {:error, "JSON #{unquote(json_file)} could not be decoded"}
      end
    end
  end

  defmacro defmemo_from_env(function_name, app_name, env_name) do
    quote do
      @spec unquote(function_name)() :: {:ok, map()} | {:error, String.t()}
      defmemo unquote(function_name)() do
        res =
          Application.get_env(unquote(app_name), unquote(env_name))

        {:ok, res}
      rescue
        _ -> {:error, "Env #{unquote(env_name)} could not be read"}
      end
    end
  end
end
