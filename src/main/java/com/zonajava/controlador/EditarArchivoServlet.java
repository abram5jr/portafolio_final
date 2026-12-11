package com.zonajava.controlador;

import config.Conexion;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet(name = "EditarArchivoServlet", urlPatterns = {"/EditarArchivoServlet"})
public class EditarArchivoServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Esto evita que las tildes o eñes se rompan al editar
        request.setCharacterEncoding("UTF-8");

        // 1. Recibimos los datos corregidos desde el Modal
        String idEvidencia = request.getParameter("idEvidencia");
        String nuevaSemana = request.getParameter("semanaEdit");
        String nuevaCategoria = request.getParameter("categoriaEdit");
        String nuevoTitulo = request.getParameter("tituloEdit");
        String nuevaDescripcion = request.getParameter("descripcionEdit");
        nuevaDescripcion = (nuevaDescripcion != null) ? nuevaDescripcion.trim() : "";
        String nuevaRuta = request.getParameter("rutaEdit");

        try (Connection con = new Conexion().getConnection()) {
            // 2. Si se envió una URL/ruta modificada, también la actualizamos
            if (nuevaRuta != null && !nuevaRuta.trim().isEmpty()) {
                nuevaRuta = nuevaRuta.trim();
                if (!nuevaRuta.startsWith("http://") && !nuevaRuta.startsWith("https://")) {
                    nuevaRuta = "https://" + nuevaRuta;
                }
                String sql = "UPDATE evidencias SET semana_id=?, categoria_archivo=?, nombre_archivo=?, descripcion=?, ruta_archivo=? WHERE id=?";
                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setInt(1, Integer.parseInt(nuevaSemana));
                    ps.setString(2, nuevaCategoria);
                    ps.setString(3, nuevoTitulo);
                    ps.setString(4, nuevaDescripcion);
                    ps.setString(5, nuevaRuta);
                    ps.setInt(6, Integer.parseInt(idEvidencia));
                    ps.executeUpdate();
                }
            } else {
                String sql = "UPDATE evidencias SET semana_id=?, categoria_archivo=?, nombre_archivo=?, descripcion=? WHERE id=?";
                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setInt(1, Integer.parseInt(nuevaSemana));
                    ps.setString(2, nuevaCategoria);
                    ps.setString(3, nuevoTitulo);
                    ps.setString(4, nuevaDescripcion);
                    ps.setInt(5, Integer.parseInt(idEvidencia));
                    ps.executeUpdate();
                }
            }

        } catch (Exception e) {
            System.out.println("Error al editar el registro: " + e.getMessage());
        }

        // CORRECCIÓN: Regresamos al panel usando la ruta segura
        response.sendRedirect(request.getContextPath() + "/admin.jsp?status=editado&tab=trabajos");
    }
}