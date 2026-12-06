import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/datasources/configuracion_local_datasource.dart';
import 'data/datasources/areas_local_datasource.dart';
import 'data/datasources/recordatorios_local_datasource.dart';
import 'data/datasources/tema_local_datasource.dart';
import 'data/datasources/tareas_local_datasource.dart';
import 'data/datasources/usuarios_local_datasource.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/areas_repository_impl.dart';
import 'data/repositories/configuracion_repository_impl.dart';
import 'data/repositories/recordatorios_repository_impl.dart';
import 'data/repositories/tareas_repository_impl.dart';
import 'data/repositories/tema_repository_impl.dart';
import 'domain/repositories/areas_repository.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/repositories/configuracion_repository.dart';
import 'domain/repositories/recordatorios_repository.dart';
import 'domain/repositories/tareas_repository.dart';
import 'domain/usecases/sembrar_tareas_pendientes.dart';
import 'domain/avisos.dart';
import 'presentation/viewmodels/avisos_coordinador.dart';
import 'domain/usecases/actualizar_datos_usuario.dart';
import 'domain/usecases/actualizar_perfil_uso.dart';
import 'domain/usecases/actualizar_rol.dart';
import 'domain/usecases/cerrar_sesion.dart';
import 'domain/usecases/confirmar_correo.dart';
import 'domain/entities/tema_app.dart';
import 'domain/usecases/eliminar_area.dart';
import 'domain/usecases/eliminar_mi_cuenta.dart';
import 'domain/usecases/eliminar_tarea.dart';
import 'domain/usecases/eliminar_usuario.dart';
import 'domain/usecases/guardar_area.dart';
import 'domain/usecases/guardar_tema.dart';
import 'domain/usecases/obtener_areas.dart';
import 'domain/usecases/obtener_tema.dart';
import 'domain/usecases/recuperar_acceso.dart';
import 'domain/usecases/guardar_configuracion.dart';
import 'domain/usecases/guardar_recordatorios.dart';
import 'domain/usecases/guardar_tarea.dart';
import 'domain/usecases/iniciar_sesion.dart';
import 'domain/usecases/iniciar_sesion_google.dart';
import 'domain/usecases/obtener_configuracion.dart';
import 'domain/usecases/obtener_panorama_global.dart';
import 'domain/usecases/obtener_recordatorios.dart';
import 'domain/usecases/obtener_tareas.dart';
import 'domain/usecases/registrar_usuario.dart';
import 'domain/usecases/restaurar_sesion.dart';
import 'domain/usecases/sembrar_cuentas_base.dart';
import 'presentation/theme/colores.dart';
import 'presentation/viewmodels/admin_view_model.dart';
import 'presentation/viewmodels/recordatorios_view_model.dart';
import 'presentation/viewmodels/sesion_view_model.dart';
import 'presentation/viewmodels/tareas_view_model.dart';
import 'presentation/viewmodels/tema_view_model.dart';
import 'presentation/views/bienvenida_screen.dart';
import 'presentation/views/shell_admin.dart';
import 'presentation/views/shell_principal.dart';
import 'presentation/views/splash_screen.dart';

/// Dónde guarda la app sus datos: cuentas, tareas, áreas, recordatorios y
/// configuración. El tema (claro/oscuro) siempre queda en el dispositivo.
class Almacen {
  final AuthRepository auth;
  final RecuperacionAcceso recuperacion;
  final TareasRepository tareas;
  final AreasRepository areas;
  final RecordatoriosRepository recordatorios;
  final ConfiguracionRepository configuracion;

  /// true: hay cuentas de fábrica (admin e invitado) que la app crea sola.
  /// Solo en la versión sin servidor.
  final bool cuentasDeFabrica;

  const Almacen({
    required this.auth,
    required this.recuperacion,
    required this.tareas,
    required this.areas,
    required this.recordatorios,
    required this.configuracion,
    this.cuentasDeFabrica = false,
  });

  /// Todo en el dispositivo (la usan las pruebas).
  factory Almacen.local(SharedPreferences prefs) {
    final auth = AuthRepositoryImpl(UsuariosLocalDataSource(prefs));
    return Almacen(
      auth: auth,
      recuperacion: RecuperarAcceso(auth),
      tareas: TareasRepositoryImpl(TareasLocalDataSource(prefs)),
      areas: AreasRepositoryImpl(AreasLocalDataSource(prefs)),
      recordatorios: RecordatoriosRepositoryImpl(
        RecordatoriosLocalDataSource(prefs),
      ),
      configuracion: ConfiguracionRepositoryImpl(
        ConfiguracionLocalDataSource(prefs),
      ),
      cuentasDeFabrica: true,
    );
  }
}

/// Composition Root: arma las dependencias a mano y devuelve la app.
/// Sin [almacen] guarda todo en el dispositivo.
RecuerdaMasApp crearRecuerdaMasApp(
  SharedPreferences prefs, {
  Almacen? almacen,
  ProgramadorAvisos avisos = const ProgramadorAvisosNulo(),
  Duration duracionSplash = const Duration(milliseconds: 1800),
}) {
  final servicio = almacen ?? Almacen.local(prefs);
  final auth = servicio.auth;
  final tareasRepo = servicio.tareas;
  final configRepo = servicio.configuracion;
  final recordatoriosRepo = servicio.recordatorios;
  final areasRepo = servicio.areas;
  final temaRepo = TemaRepositoryImpl(TemaLocalDataSource(prefs));
  final actualizarDatos = ActualizarDatosUsuario(auth);

  final sesion = SesionViewModel(
    restaurarSesion: RestaurarSesion(auth),
    registrarUsuario: RegistrarUsuario(auth, tareasRepo, configRepo),
    iniciarSesionUseCase: IniciarSesion(auth),
    cerrarSesionUseCase: CerrarSesion(auth),
    actualizarPerfilUso: ActualizarPerfilUso(auth),
    actualizarDatosUsuario: actualizarDatos,
    sembrarCuentasBase: servicio.cuentasDeFabrica
        ? SembrarCuentasBase(auth, tareasRepo)
        : null,
    eliminarMiCuentaUseCase: EliminarMiCuenta(
      auth,
      tareasRepo,
      recordatoriosRepo,
      areasRepo,
    ),
    recuperarAcceso: servicio.recuperacion,
    confirmarCorreoUseCase: ConfirmarCorreo(auth),
    iniciarSesionGoogleUseCase: IniciarSesionGoogle(auth),
    sembrarTareasPendientes: SembrarTareasPendientes(auth, tareasRepo),
    duracionSplash: duracionSplash,
  );
  final tareas = TareasViewModel(
    obtenerTareas: ObtenerTareas(tareasRepo),
    guardarTarea: GuardarTarea(tareasRepo, auth),
    eliminarTarea: EliminarTarea(tareasRepo, auth),
    obtenerAreas: ObtenerAreas(areasRepo),
    guardarArea: GuardarArea(areasRepo, auth),
    eliminarArea: EliminarArea(areasRepo, tareasRepo, auth),
  );
  final admin = AdminViewModel(
    obtenerPanorama: ObtenerPanoramaGlobal(auth, tareasRepo),
    obtenerConfiguracion: ObtenerConfiguracion(configRepo),
    guardarConfiguracion: GuardarConfiguracion(auth, configRepo),
    actualizarRol: ActualizarRol(auth),
    actualizarDatos: actualizarDatos,
    eliminarUsuario: EliminarUsuario(auth, tareasRepo),
  );
  final recordatorios = RecordatoriosViewModel(
    obtenerRecordatorios: ObtenerRecordatorios(recordatoriosRepo),
    guardarRecordatorios: GuardarRecordatorios(recordatoriosRepo, auth),
  );
  final tema = TemaViewModel(
    obtenerTema: ObtenerTema(temaRepo),
    guardarTema: GuardarTema(temaRepo),
  );
  return RecuerdaMasApp(
    sesion: sesion,
    tema: tema,
    tareas: tareas,
    admin: admin,
    recordatorios: recordatorios,
    avisos: AvisosCoordinador(
      sesion: sesion,
      tareas: tareas,
      recordatorios: recordatorios,
      programador: avisos,
    ),
  );
}

class RecuerdaMasApp extends StatefulWidget {
  final SesionViewModel sesion;
  final TareasViewModel tareas;
  final AdminViewModel admin;
  final RecordatoriosViewModel recordatorios;
  final TemaViewModel tema;

  /// Mantiene programadas las notificaciones (null: sin notificaciones).
  final AvisosCoordinador? avisos;

  const RecuerdaMasApp({
    this.avisos,
    super.key,
    required this.tema,
    required this.sesion,
    required this.tareas,
    required this.admin,
    required this.recordatorios,
  });

  @override
  State<RecuerdaMasApp> createState() => _RecuerdaMasAppState();
}

class _RecuerdaMasAppState extends State<RecuerdaMasApp> {
  @override
  void initState() {
    super.initState();
    widget.tema.cargar();
    widget.sesion.arrancar();
  }

  /// Modo oscuro: invierte la luminosidad de toda la interfaz conservando los
  /// tonos (equivale a `invert(1) hue-rotate(180deg)`). Así los colores de
  /// marca siguen reconociéndose sin duplicar cada pantalla.
  static const _filtroOscuro = ColorFilter.matrix(<double>[
    0.574, -1.430, -0.144, 0, 255, //
    -0.426, -0.430, -0.144, 0, 255, //
    -0.426, -1.430, 0.856, 0, 255, //
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.tema,
      builder: (context, _) => _construir(context),
    );
  }

  Widget _construir(BuildContext context) {
    return MaterialApp(
      title: 'Recuerda Más',
      builder: (context, child) {
        final oscuro = switch (widget.tema.tema) {
          TemaApp.oscuro => true,
          TemaApp.claro => false,
          TemaApp.sistema =>
            MediaQuery.platformBrightnessOf(context) == Brightness.dark,
        };
        final contenido = child ?? const SizedBox.shrink();
        if (!oscuro) return contenido;
        return ColorFiltered(colorFilter: _filtroOscuro, child: contenido);
      },
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colores.coral,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      // La pantalla raíz depende del estado de sesión: splash -> bienvenida
      // (sin sesión) o la app (con sesión). El cambio se hace con un fundido.
      home: ListenableBuilder(
        listenable: widget.sesion,
        builder: (context, _) {
          final Widget pantalla = switch (widget.sesion.estado) {
            EstadoSesion.cargando => const SplashScreen(
              key: ValueKey('splash'),
            ),
            EstadoSesion.sinSesion => BienvenidaScreen(
              key: const ValueKey('bienvenida'),
              sesion: widget.sesion,
            ),
            EstadoSesion.activa =>
              widget.sesion.usuario!.rol.esAdministrador
                  ? ShellAdmin(
                      key: ValueKey('admin_${widget.sesion.usuario!.id}'),
                      sesion: widget.sesion,
                      admin: widget.admin,
                      tema: widget.tema,
                    )
                  : ShellPrincipal(
                      key: ValueKey('app_${widget.sesion.usuario!.id}'),
                      sesion: widget.sesion,
                      tareas: widget.tareas,
                      recordatorios: widget.recordatorios,
                      tema: widget.tema,
                    ),
          };
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            child: pantalla,
          );
        },
      ),
    );
  }
}
