<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.*, java.util.*, config.Conexion" %>

<%
    // Cargamos todas las semanas una sola vez para usarlas en el formulario y en los modales de edición
    List<String[]> listaSemanas = new ArrayList<>();
    try (Connection conSem = new Conexion().getConnection();
         PreparedStatement psSem = conSem.prepareStatement("SELECT id, numero_semana, titulo_semana FROM semanas ORDER BY numero_semana ASC");
         ResultSet rsSem = psSem.executeQuery()) {
        while (rsSem.next()) {
            listaSemanas.add(new String[]{
                String.valueOf(rsSem.getInt("id")),
                String.valueOf(rsSem.getInt("numero_semana")),
                rsSem.getString("titulo_semana")
            });
        }
    } catch (Exception e) { }
%>

<style>
    /* Estilos mejorados para la tabla interactiva de Evidencias */
    .table-evidencias th {
        color: #888;
        font-family: 'Orbitron', sans-serif;
        font-size: 0.75rem;
        letter-spacing: 1px;
        border-bottom: 1px solid #333;
        padding-bottom: 15px;
    }
    .table-evidencias td {
        vertical-align: middle;
        border-bottom: 1px solid #222;
        color: #ddd;
    }
    .fila-separadora {
        background: rgba(0, 243, 255, 0.04);
        border-left: 4px solid var(--neon-cyan, #00f3ff);
        transition: all 0.3s ease;
    }
    .fila-separadora:hover {
        background: rgba(0, 243, 255, 0.1) !important;
        box-shadow: inset 0 0 15px rgba(0, 243, 255, 0.1);
    }
    .fila-evidencia {
        background: rgba(255, 255, 255, 0.01);
        transition: 0.2s ease;
    }
    .fila-evidencia:hover {
        background: rgba(188, 19, 254, 0.08) !important;
    }
    /* Selector Neón Archivo vs Enlace */
    .tipo-recurso-box {
        display: grid;
        grid-template-columns: 1fr 1fr;
        gap: 10px;
    }
    .tipo-recurso-btn {
        cursor: pointer;
        padding: 10px;
        text-align: center;
        border-radius: 8px;
        border: 1px solid #444;
        background: rgba(255, 255, 255, 0.02);
        color: #bbb;
        font-family: 'Orbitron', sans-serif;
        font-size: 0.72rem;
        letter-spacing: 1px;
        transition: all 0.25s ease;
    }
    .tipo-recurso-btn.active {
        border-color: var(--neon-cyan, #00f3ff);
        background: rgba(0, 243, 255, 0.12);
        color: #fff;
        box-shadow: 0 0 12px rgba(0, 243, 255, 0.25);
    }
    .tipo-tag {
        display: inline-block;
        font-family: 'Orbitron', sans-serif;
        font-size: 0.62rem;
        padding: 2px 7px;
        border-radius: 4px;
        margin-top: 4px;
        letter-spacing: 0.5px;
    }
</style>

<div class="section-header">
    <span class="section-subtitle">SISTEMA DE ARCHIVOS</span>
    <h2 class="section-title">GESTOR DE <span class="text-cyan" style="color: var(--neon-cyan, #00f3ff);">EVIDENCIAS</span></h2>
    <p class="section-desc">Carga documentos, archivos ZIP/APK o enlaces externos correspondientes a cada semana académica.</p>
</div>

<div class="row g-4">
    <div class="col-lg-4">
        <div class="admin-card h-100" style="border-color: var(--neon-cyan, #00f3ff);">
            <div class="admin-card-header" style="border-color: var(--neon-cyan, #00f3ff); color: var(--neon-cyan, #00f3ff);">
                <h5 class="m-0" style="font-size: 1.1rem; font-family: 'Orbitron', sans-serif;">⬆️ SUBIR NUEVA EVIDENCIA</h5>
            </div>
            <div class="card-body p-4">
                <form action="${pageContext.request.contextPath}/SubirArchivoServlet" method="POST" enctype="multipart/form-data">
                    <div class="mb-4">
                        <label class="form-label" style="color: #bbb;">Seleccionar Semana</label>
                        <select class="form-select" name="semana" required style="background: rgba(255,255,255,0.03); border: 1px solid #444; color: #fff;">
                            <option value="" selected disabled>-- Elige una fase --</option>
                            <%
                                for (String[] sem : listaSemanas) {
                                    out.print("<option value='" + sem[0] + "'>Semana " + sem[1] + " - " + sem[2] + "</option>");
                                }
                            %>
                        </select>
                    </div>
                    <div class="mb-4">
                        <label class="form-label" style="color: #bbb;">Categoría</label>
                        <div class="d-flex gap-4 mt-2">
                            <div class="form-check">
                                <input class="form-check-input" type="radio" name="categoria" id="catActividad" value="ACTIVIDAD" required>
                                <label class="form-check-label text-white" for="catActividad">📄 Actividad</label>
                            </div>
                            <div class="form-check">
                                <input class="form-check-input" type="radio" name="categoria" id="catTarea" value="TAREA">
                                <label class="form-check-label text-white" for="catTarea">🖼️ Tarea</label>
                            </div>
                        </div>
                    </div>

                    <!-- SELECTOR DE TIPO DE RECURSO: ARCHIVO O ENLACE -->
                    <div class="mb-4">
                        <label class="form-label" style="color: #bbb;">Tipo de Recurso</label>
                        <input type="hidden" name="tipoRecurso" id="tipoRecursoInput" value="ARCHIVO">
                        <div class="tipo-recurso-box mt-1">
                            <div id="btnTipoArchivo" class="tipo-recurso-btn active" onclick="cambiarTipoRecurso('ARCHIVO')">
                                📁 ARCHIVO / APK
                            </div>
                            <div id="btnTipoEnlace" class="tipo-recurso-btn" onclick="cambiarTipoRecurso('ENLACE')">
                                🔗 ENLACE (URL)
                            </div>
                        </div>
                    </div>

                    <div class="mb-4">
                        <label class="form-label" style="color: #bbb;">Título de la Evidencia</label>
                        <input type="text" class="form-control" name="tituloArchivo" placeholder="Ej: App Inventario Cocharcas (.apk)" required style="background: rgba(255,255,255,0.03); border: 1px solid #444; color: #fff;">
                    </div>

                    <!-- NUEVO CAMPO DE DESCRIPCIÓN -->
                    <div class="mb-4">
                        <label class="form-label" style="color: #bbb;">Descripción</label>
                        <textarea class="form-control" name="descripcionArchivo" rows="3" placeholder="Describe brevemente de qué trata esta evidencia..." style="background: rgba(255,255,255,0.03); border: 1px solid #444; color: #fff;"></textarea>
                    </div>

                    <!-- CONTENEDOR PARA SUBIR ARCHIVO (PDF, IMG, ZIP, APK, ETC.) -->
                    <div class="mb-5" id="bloqueArchivo">
                        <label class="form-label" style="color: #bbb;">Adjuntar Archivo (PDF, Img, ZIP, APK)</label>
                        <input type="file" class="form-control" id="inputArchivoFisico" name="archivoFisico" accept=".pdf,.png,.jpg,.jpeg,.webp,.gif,.zip,.rar,.7z,.apk,.doc,.docx,.xls,.xlsx,.ppt,.pptx" required style="background: rgba(255,255,255,0.03); border: 1px solid #444; color: #fff;">
                        <small class="d-block mt-2" style="color: #777; font-size: 0.72rem;">
                            Formatos admitidos: PDF, imágenes, ZIP, RAR y APK. (Si el APK pesa más de 10 MB, usa la opción "Enlace" con GitHub Releases o Drive).
                        </small>
                    </div>

                    <!-- CONTENEDOR PARA SUBIR ENLACE WEB O DESCARGA DIRECTA -->
                    <div class="mb-5" id="bloqueEnlace" style="display: none;">
                        <label class="form-label" style="color: var(--neon-cyan, #00f3ff);">Pegar Enlace (URL)</label>
                        <input type="url" class="form-control" id="inputUrlEnlace" name="urlEnlace" placeholder="https://github.com/... o enlace directo .apk" style="background: rgba(255,255,255,0.03); border: 1px solid #444; color: #fff;">
                        <small class="d-block mt-2" style="color: #777; font-size: 0.72rem;">
                            Acepta enlaces web (GitHub, demos, Drive) y enlaces de descarga directa (.apk / .zip).
                        </small>
                    </div>

                    <button type="submit" class="btn w-100 py-2" style="background: transparent; border: 2px solid var(--neon-cyan, #00f3ff); color: var(--neon-cyan, #00f3ff); font-family: 'Orbitron', sans-serif; transition: 0.3s;" onmouseover="this.style.background='var(--neon-cyan, #00f3ff)'; this.style.color='#000'; this.style.boxShadow='0 0 15px rgba(0, 243, 255, 0.5)';" onmouseout="this.style.background='transparent'; this.style.color='var(--neon-cyan, #00f3ff)'; this.style.boxShadow='none';">EJECUTAR CARGA</button>
                </form>
            </div>
        </div>
    </div>

    <div class="col-lg-8">
        <div class="admin-card h-100" style="border-color: var(--neon-purple, #bc13fe);">
            <div class="admin-card-header" style="border-color: var(--neon-purple, #bc13fe); color: var(--neon-purple, #bc13fe);">
                <h5 class="m-0" style="font-size: 1.1rem; font-family: 'Orbitron', sans-serif;">📂 REGISTROS POR SEMANA</h5>
            </div>
            <div class="card-body p-4 table-responsive">
                <table class="table table-borderless table-evidencias w-100 m-0">
                    <thead>
                        <tr>
                            <th>SEMANA</th>
                            <th>CATEGORÍA</th>
                            <th>ARCHIVO / ENLACE</th>
                            <th class="text-end">ACCIÓN</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            try (Connection con = new Conexion().getConnection()) {
                                String sql = "SELECT s.numero_semana, s.titulo_semana, e.semana_id, e.categoria_archivo, e.nombre_archivo, e.descripcion, e.ruta_archivo, e.id " +
                                             "FROM evidencias e INNER JOIN semanas s ON e.semana_id = s.id " +
                                             "ORDER BY s.numero_semana ASC, e.id DESC";

                                try (PreparedStatement ps = con.prepareStatement(sql);
                                     ResultSet rs = ps.executeQuery()) {

                                    int ultimaSemanaVista = -1;

                                    while (rs.next()) {
                                        int idEvidencia = rs.getInt("id");
                                        int idSemana = rs.getInt("semana_id");
                                        int numeroSemana = rs.getInt("numero_semana");
                                        String tituloSemana = rs.getString("titulo_semana");
                                        String categoria = rs.getString("categoria_archivo");
                                        String nombreArchivo = rs.getString("nombre_archivo") != null ? rs.getString("nombre_archivo") : "";
                                        String descripcionEvidencia = rs.getString("descripcion") != null ? rs.getString("descripcion") : "";
                                        String rutaArchivo = rs.getString("ruta_archivo") != null ? rs.getString("ruta_archivo") : "";
                                        String rutaLower = rutaArchivo.toLowerCase();

                                        // Detectamos el tipo de recurso para mostrar una etiqueta visual
                                        boolean esApk = rutaLower.endsWith(".apk") || rutaLower.contains(".apk?");
                                        boolean esZip = rutaLower.endsWith(".zip") || rutaLower.endsWith(".rar") || rutaLower.endsWith(".7z") || rutaLower.contains(".zip?");
                                        boolean esCloudinary = rutaLower.contains("res.cloudinary.com");
                                        boolean esEnlace = !esCloudinary && !esApk && !esZip;

                                        String tipoBadgeHtml;
                                        if (esApk) {
                                            tipoBadgeHtml = "<span class='tipo-tag' style='background: rgba(57,255,20,0.12); color: #39ff14; border: 1px solid rgba(57,255,20,0.5);'>🤖 APK</span>";
                                        } else if (esZip) {
                                            tipoBadgeHtml = "<span class='tipo-tag' style='background: rgba(0,243,255,0.12); color: #00f3ff; border: 1px solid rgba(0,243,255,0.5);'>📦 ZIP</span>";
                                        } else if (esEnlace) {
                                            tipoBadgeHtml = "<span class='tipo-tag' style='background: rgba(188,19,254,0.15); color: #e284ff; border: 1px solid rgba(188,19,254,0.6);'>🔗 ENLACE</span>";
                                        } else {
                                            tipoBadgeHtml = "<span class='tipo-tag' style='background: rgba(255,255,255,0.06); color: #aaa; border: 1px solid #444;'>📄 ARCHIVO</span>";
                                        }

                                        String nombreSeguro = nombreArchivo.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
                                        String descSegura = descripcionEvidencia.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
                                        String rutaSegura = rutaArchivo.replace("\"", "&quot;");

                                        // DISEÑO DEL SEPARADOR DESPLEGABLE NEÓN
                                        if (idSemana != ultimaSemanaVista) {
                                            out.print("<tr class='fila-separadora' onclick='toggleSemana(" + idSemana + ")' style='cursor: pointer;'>");
                                            out.print("<td colspan='4' class='text-start' style='padding: 18px 15px;'>");
                                            out.print("<span id='icon-semana-" + idSemana + "' style='display:inline-block; width: 25px; color: #888; transition: 0.3s; font-size: 0.8rem;'>▶</span>");
                                            out.print("<span style='color: #fff; font-family: \"Orbitron\", sans-serif; font-size: 1.05rem; letter-spacing: 1px; font-weight: 700;'>SEMANA " + numeroSemana + "</span>");
                                            out.print("<span style='color: var(--neon-cyan, #00f3ff); font-size: 0.85rem; margin-left: 15px; letter-spacing: 1px; opacity: 0.8;'>// " + tituloSemana.toUpperCase() + "</span>");
                                            out.print("</td></tr>");
                                            ultimaSemanaVista = idSemana;
                                        }

                                        String badgeStyle = categoria.equals("ACTIVIDAD")
                                                ? "background: rgba(188, 19, 254, 0.15); color: var(--neon-purple, #bc13fe); border: 1px solid var(--neon-purple, #bc13fe);"
                                                : "background: rgba(57, 255, 20, 0.15); color: var(--neon-green, #39ff14); border: 1px solid var(--neon-green, #39ff14);";
                        %>
                                <!-- FILAS DE ARCHIVOS OCULTAS POR DEFECTO -->
                                <tr class="fila-semana-<%= idSemana %> fila-evidencia" style="display: none;">
                                    <td class="ps-4">Semana <%= numeroSemana %></td>
                                    <td><span class="badge" style="<%= badgeStyle %>"><%= categoria %></span></td>
                                    <td class="small" style="max-width: 210px; word-wrap: break-word; word-break: break-word; white-space: normal;">
                                        <div class="text-white"><%= nombreSeguro %></div>
                                        <% if (!descripcionEvidencia.isEmpty()) { %>
                                            <div style="color: #888; font-size: 0.72rem; margin-top: 2px;"><%= descSegura %></div>
                                        <% } %>
                                        <%= tipoBadgeHtml %>
                                    </td>
                                    <td class="text-end" style="white-space: nowrap;">

                                        <button class="btn btn-sm py-0 px-2" style="border: 1px solid var(--neon-cyan, #00f3ff); color: var(--neon-cyan, #00f3ff); background: transparent;" data-bs-toggle="modal" data-bs-target="#editModal<%= idEvidencia %>">✏️</button>
                                        <a href="${pageContext.request.contextPath}/EliminarArchivoServlet?id=<%= idEvidencia %>" class="btn btn-sm py-0 px-2 ms-1" onclick="return confirm('¿Estás seguro de que deseas eliminar este registro?');" style="border: 1px solid #ff3366; color: #ff3366; background: transparent; text-decoration: none;">❌</a>

                                        <!-- MODAL DE EDICIÓN -->
                                        <div class="modal fade text-start" id="editModal<%= idEvidencia %>" tabindex="-1" aria-hidden="true">
                                            <div class="modal-dialog modal-dialog-centered">
                                                <div class="modal-content" style="background-color: var(--card-bg, #121218); border: 2px solid var(--neon-cyan, #00f3ff); box-shadow: 0 0 30px rgba(0, 243, 255, 0.2);">
                                                    <div class="modal-header" style="border-bottom: 1px dashed var(--neon-cyan, #00f3ff);">
                                                        <h5 class="modal-title" style="color: var(--neon-cyan, #00f3ff); font-family: 'Orbitron', sans-serif;">EDITAR REGISTRO</h5>
                                                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                                                    </div>
                                                    <div class="modal-body p-4">
                                                        <form action="${pageContext.request.contextPath}/EditarArchivoServlet" method="POST">
                                                            <input type="hidden" name="idEvidencia" value="<%= idEvidencia %>">

                                                            <div class="mb-3">
                                                                <label class="form-label" style="color: #bbb;">SEMANA</label>
                                                                <select class="form-select" name="semanaEdit" required style="background: #09090b; border: 1px solid #444; color: #fff;">
                                                                    <%
                                                                        for (String[] sem : listaSemanas) {
                                                                            int semId = Integer.parseInt(sem[0]);
                                                                            out.print("<option value='" + sem[0] + "' " + (idSemana == semId ? "selected" : "") + ">Semana " + sem[1] + " - " + sem[2] + "</option>");
                                                                        }
                                                                    %>
                                                                </select>
                                                            </div>

                                                            <div class="mb-3">
                                                                <label class="form-label" style="color: #bbb;">CATEGORÍA</label>
                                                                <select class="form-select" name="categoriaEdit" required style="background: #09090b; border: 1px solid #444; color: #fff;">
                                                                    <option value="ACTIVIDAD" <%= categoria.equals("ACTIVIDAD") ? "selected" : "" %>>Actividad</option>
                                                                    <option value="TAREA" <%= categoria.equals("TAREA") ? "selected" : "" %>>Tarea</option>
                                                                </select>
                                                            </div>

                                                            <div class="mb-3">
                                                                <label class="form-label" style="color: #bbb;">TÍTULO</label>
                                                                <input type="text" class="form-control" name="tituloEdit" value="<%= nombreSeguro %>" required style="background: #09090b; border: 1px solid #444; color: #fff;">
                                                            </div>

                                                            <div class="mb-3">
                                                                <label class="form-label" style="color: #bbb;">DESCRIPCIÓN</label>
                                                                <textarea class="form-control" name="descripcionEdit" rows="3" style="background: #09090b; border: 1px solid #444; color: #fff;"><%= descSegura %></textarea>
                                                            </div>

                                                            <div class="mb-4">
                                                                <label class="form-label" style="color: #bbb;">ENLACE / RUTA DEL RECURSO</label>
                                                                <input type="url" class="form-control" name="rutaEdit" value="<%= rutaSegura %>" required style="background: #09090b; border: 1px solid #444; color: #fff;">
                                                            </div>

                                                            <button type="submit" class="btn w-100 py-2" style="background: transparent; border: 2px solid var(--neon-cyan, #00f3ff); color: var(--neon-cyan, #00f3ff); font-family: 'Orbitron', sans-serif;">GUARDAR CAMBIOS</button>
                                                        </form>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>

                                    </td>
                                </tr>
                        <%
                                    }
                                }
                            } catch (Exception e) {
                                out.println("<tr><td colspan='4'>Error al cargar datos: " + e.getMessage() + "</td></tr>");
                            }
                        %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<!-- SCRIPTS DE INTERACCIÓN: ACORDEÓN Y CAMBIO ARCHIVO / ENLACE -->
<script>
    function cambiarTipoRecurso(tipo) {
        var inputTipo = document.getElementById('tipoRecursoInput');
        var btnArchivo = document.getElementById('btnTipoArchivo');
        var btnEnlace = document.getElementById('btnTipoEnlace');
        var bloqueArchivo = document.getElementById('bloqueArchivo');
        var bloqueEnlace = document.getElementById('bloqueEnlace');
        var inputArchivo = document.getElementById('inputArchivoFisico');
        var inputUrl = document.getElementById('inputUrlEnlace');

        inputTipo.value = tipo;

        if (tipo === 'ENLACE') {
            btnEnlace.classList.add('active');
            btnArchivo.classList.remove('active');
            bloqueArchivo.style.display = 'none';
            bloqueEnlace.style.display = 'block';
            inputArchivo.removeAttribute('required');
            inputArchivo.value = '';
            inputUrl.setAttribute('required', 'required');
        } else {
            btnArchivo.classList.add('active');
            btnEnlace.classList.remove('active');
            bloqueArchivo.style.display = 'block';
            bloqueEnlace.style.display = 'none';
            inputUrl.removeAttribute('required');
            inputUrl.value = '';
            inputArchivo.setAttribute('required', 'required');
        }
    }

    function toggleSemana(idSemana) {
        var filas = document.querySelectorAll('.fila-semana-' + idSemana);
        var icono = document.getElementById('icon-semana-' + idSemana);
        var isExpanded = false;

        filas.forEach(function(fila) {
            // Si está oculto, lo mostramos (desplegar)
            if (fila.style.display === 'none') {
                fila.style.display = 'table-row';
                isExpanded = true;
            } else {
                // Si está visible, lo ocultamos (colapsar)
                fila.style.display = 'none';
                isExpanded = false;
            }
        });

        // Animación visual del ícono de flecha
        if (icono) {
            icono.innerHTML = isExpanded ? "▼" : "▶";
            icono.style.color = isExpanded ? "var(--neon-cyan, #00f3ff)" : "#888";
            icono.style.textShadow = isExpanded ? "0 0 10px rgba(0, 243, 255, 0.8)" : "none";
        }
    }
</script>