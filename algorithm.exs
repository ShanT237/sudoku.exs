defmodule Sudoku do
  # -------------------------------------------------------------
  # Punto de entrada principal del módulo
  # -------------------------------------------------------------
  # La función `solve/1` recibe una cuadrícula (grid) de Sudoku
  # y aplica el algoritmo de backtracking para resolverla.
  # Si no hay solución posible, retorna `:no_solution`.
  def solve(grid) do
    case backtrack(grid) do
      nil -> :no_solution
      solved -> solved
    end
  end

  # -------------------------------------------------------------
  # Algoritmo principal de Backtracking (búsqueda recursiva)
  # -------------------------------------------------------------
  # Esta función intenta llenar cada celda vacía (con valor 0)
  # con un número del 1 al 9, verificando si es válido.
  # Si en algún punto no hay valores posibles, retrocede.
  defp backtrack(grid) do
    case find_empty(grid) do
      # Si no hay más celdas vacías, el Sudoku está resuelto
      nil ->
        grid

      # Si hay una celda vacía, se prueban los valores del 1 al 9
      {r, c} ->
        Enum.find_value(1..9, fn n ->
          if valid?(grid, r, c, n) do
            # Se crea una nueva versión del grid con el valor colocado
            new_grid = put(grid, r, c, n)

            # Llamada recursiva: intenta resolver con este nuevo estado
            case backtrack(new_grid) do
              nil -> nil       # Si no se pudo resolver, retrocede
              solved -> solved # Si se resolvió, retorna la solución
            end
          else
            nil
          end
        end)
    end
  end

  # -------------------------------------------------------------
  # Buscar la primera celda vacía (valor 0)
  # -------------------------------------------------------------
  # Recorre la matriz fila por fila y columna por columna,
  # devolviendo las coordenadas {r, c} del primer cero encontrado.
  defp find_empty(grid) do
    Enum.find_value(0..8, fn r ->
      Enum.find_value(0..8, fn c ->
        if Enum.at(Enum.at(grid, r), c) == 0, do: {r, c}, else: nil
      end)
    end)
  end

  # -------------------------------------------------------------
  # Validación de un número en una posición
  # -------------------------------------------------------------
  # Un número n es válido en la posición (r, c) si:
  #   1. No aparece en la misma fila.
  #   2. No aparece en la misma columna.
  #   3. No aparece en el subcuadro 3×3 correspondiente.
  defp valid?(grid, r, c, n) do
    not in_row?(grid, r, n) and
      not in_col?(grid, c, n) and
      not in_box?(grid, r, c, n)
  end

  # -------------------------------------------------------------
  # Verifica si el número está en la fila
  defp in_row?(grid, r, n) do
    Enum.member?(Enum.at(grid, r), n)
  end

  # -------------------------------------------------------------
  # Verifica si el número está en la columna
  defp in_col?(grid, c, n) do
    Enum.member?((for row <- grid, do: Enum.at(row, c)), n)
  end

  # -------------------------------------------------------------
  # Verifica si el número está en el subcuadro 3×3 correspondiente
  defp in_box?(grid, r, c, n) do
    # Determina la fila y columna inicial del bloque 3x3
    box_r = div(r, 3) * 3
    box_c = div(c, 3) * 3

    # Extrae todos los valores del bloque 3×3
    box_vals =
      for rr <- box_r..(box_r + 2),
          cc <- box_c..(box_c + 2),
          do: Enum.at(Enum.at(grid, rr), cc)

    Enum.member?(box_vals, n)
  end

  # -------------------------------------------------------------
  # Inserta un número en una posición (r, c) y devuelve una nueva lista
  # -------------------------------------------------------------
  # `List.update_at` reemplaza una fila, y `List.replace_at` reemplaza
  # una celda específica dentro de esa fila.
  defp put(grid, r, c, n) do
    List.update_at(grid, r, fn row ->
      List.replace_at(row, c, n)
    end)
  end

  # -------------------------------------------------------------
  # Impresión del Sudoku con formato visual
  # -------------------------------------------------------------
  # Esta función imprime el tablero de forma legible,
  # utilizando bordes para separar los subcuadros 3×3.
  def print(grid) do
    IO.puts("┌───────┬───────┬───────┐")

    Enum.with_index(grid)
    |> Enum.each(fn {row, i} ->
      # Divide cada fila en grupos de 3 y reemplaza ceros por "."
      row_str =
        row
        |> Enum.chunk_every(3)
        |> Enum.map(fn group ->
          Enum.map(group, fn
            0 -> "."   # Representa celdas vacías
            n -> Integer.to_string(n)
          end)
          |> Enum.join(" ")
        end)
        |> Enum.join(" │ ")

      # Imprime la fila con separadores verticales
      IO.puts("│ " <> row_str <> " │")

      # Dibuja las líneas horizontales del tablero
      cond do
        i == 8 -> IO.puts("└───────┴───────┴───────┘")
        rem(i + 1, 3) == 0 -> IO.puts("├───────┼───────┼───────┤")
        true -> :ok
      end
    end)
  end
end

# -------------------------------------------------------------
# Ejemplo de uso del módulo
# -------------------------------------------------------------
grid = [
  [5, 3, 0, 0, 7, 0, 0, 0, 0],
  [6, 0, 0, 1, 9, 5, 0, 0, 0],
  [0, 9, 8, 0, 0, 0, 0, 6, 0],
  [8, 0, 0, 0, 6, 0, 0, 0, 3],
  [4, 0, 0, 8, 0, 3, 0, 0, 1],
  [7, 0, 0, 0, 2, 0, 0, 0, 6],
  [0, 6, 0, 0, 0, 0, 2, 8, 0],
  [0, 0, 0, 4, 1, 9, 0, 0, 5],
  [0, 0, 0, 0, 8, 0, 0, 7, 9]
]

Sudoku.print(grid)
IO.puts("\n→ Resolviendo...\n")
sol = Sudoku.solve(grid)
Sudoku.print(sol)
