package com.zonajava.controlador;

import com.cloudinary.Cloudinary;
import com.cloudinary.utils.ObjectUtils;
import config.Conexion;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.util.Map;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

@WebServlet(name = "SubirArchivoServlet", urlPatterns = {"/SubirArchivoServlet"})
// Configuramos el Servlet para recibir archivos multipart grandes (incluyendo ZIP y APK)
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 2,
    maxFileSize = 1024 * 1024 * 100,
    maxRequestSize = 1024 * 1024 * 120
)
public class SubirArchivoServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        File tempFile = null;
        File tempDir = null;

        try {
            // 1. Recibir datos del formulario
            int idSemana = Integer.parseInt(request.getParameter("semana"));
            String categoria = request.getParameter("categoria");
            String tituloArchivo = request.getParameter("tituloArchivo");
            String descripcionArchivo = request.getParameter("descripcionArchivo");
            descripcionArchivo = (descripcionArchivo != null) ? descripcionArchivo.trim() : "";
            String tipoRecurso = request.getParameter("tipoRecurso");
            String rutaFinal;

            // 2. Verificar si es un ENLACE WEB o un ARCHIVO FÍSICO
            if ("ENLACE".equalsIgnoreCase(tipoRecurso)) {
                String urlEnlace = request.getParameter("urlEnlace");
                if (urlEnlace == null || urlEnlace.trim().isEmpty()) {
                    throw new IllegalArgumentException("El enlace está vacío.");
                }
                urlEnlace = urlEnlace.trim();
                if (!urlEnlace.startsWith("http://") && !urlEnlace.startsWith("https://")) {
                    urlEnlace = "https://" + urlEnlace;
                }
                rutaFinal = urlEnlace;
            } else {
                Part filePart = request.getPart("archivoFisico");
                if (filePart == null || filePart.getSize() == 0) {
                    throw new IllegalArgumentException("No se seleccionó ningún archivo.");
                }

                // Configuración segura de Cloudinary (lee las variables de entorno)
                Cloudinary cloudinary = new Cloudinary(ObjectUtils.asMap(
                    "cloud_name", System.getenv("CLOUD_NAME"),
                    "api_key", System.getenv("API_KEY"),
                    "api_secret", System.getenv("API_SECRET"),
                    "secure", true
                ));

                // 3. Crear un archivo temporal seguro conservando su nombre limpio y extensión
                String submittedName = Paths.get(filePart.getSubmittedFileName()).getFileName().toString();
                String cleanFileName = submittedName.replaceAll("[^a-zA-Z0-9._-]", "_");
                tempDir = Files.createTempDirectory("upload_").toFile();
                tempFile = new File(tempDir, cleanFileName);

                try (InputStream is = filePart.getInputStream();
                     FileOutputStream fos = new FileOutputStream(tempFile)) {
                    byte[] buffer = new byte[8192];
                    int bytesRead;
                    while ((bytesRead = is.read(buffer)) != -1) {
                        fos.write(buffer, 0, bytesRead);
                    }
                }

                // 4. Determinar tipo de recurso para Cloudinary (raw para APK, ZIP, RAR, Office)
                String lowerName = cleanFileName.toLowerCase();
                boolean isRawFile = lowerName.endsWith(".apk")
                        || lowerName.endsWith(".zip")
                        || lowerName.endsWith(".rar")
                        || lowerName.endsWith(".7z")
                        || lowerName.endsWith(".doc")
                        || lowerName.endsWith(".docx")
                        || lowerName.endsWith(".xls")
                        || lowerName.endsWith(".xlsx")
                        || lowerName.endsWith(".ppt")
                        || lowerName.endsWith(".pptx")
                        || lowerName.endsWith(".txt");

                Map uploadParams = ObjectUtils.asMap(
                    "resource_type", isRawFile ? "raw" : "auto",
                    "use_filename", true,
                    "unique_filename", true
                );

                // Subir a la nube y obtener la URL permanente
                Map uploadResult = cloudinary.uploader().upload(tempFile, uploadParams);
                rutaFinal = uploadResult.get("secure_url").toString();
            }

            // 5. Registrar la evidencia en TiDB con título, descripción y enlace/archivo
            try (Connection con = new Conexion().getConnection();
                 PreparedStatement ps = con.prepareStatement(
                     "INSERT INTO evidencias (semana_id, categoria_archivo, nombre_archivo, descripcion, ruta_archivo) VALUES (?, ?, ?, ?, ?)"
                 )) {
                ps.setInt(1, idSemana);
                ps.setString(2, categoria);
                ps.setString(3, tituloArchivo);
                ps.setString(4, descripcionArchivo);
                ps.setString(5, rutaFinal);
                ps.executeUpdate();
            }

            // Redirigir con alerta de éxito
            response.sendRedirect(request.getContextPath() + "/admin.jsp?status=exito&tab=trabajos");

        } catch (Exception e) {
            System.out.println("Error grave al procesar la evidencia: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin.jsp?status=error&tab=trabajos");
        } finally {
            // Limpieza segura de archivos temporales
            if (tempFile != null && tempFile.exists()) {
                tempFile.delete();
            }
            if (tempDir != null && tempDir.exists()) {
                tempDir.delete();
            }
        }
    }
}