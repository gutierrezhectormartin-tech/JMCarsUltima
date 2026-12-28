--si la base de datos existe la borro------------------------------------------------------
USE master
GO
 
IF EXISTS(SELECT * FROM SysDataBases WHERE name='JMCars')
BEGIN
	DROP DATABASE JMCars
END
go
 
--creo la base de datos---------------------------------------------------------------------
CREATE DATABASE JMCars
GO

ALTER DATABASE JMCars SET AUTO_CLOSE OFF
GO

USE JMCars
go
 
---------------------------------
-- TABLAS
---------------------------------
CREATE TABLE Usuario
(
	IdUsuario INT IDENTITY PRIMARY KEY, 
	NombreCompleto  VARCHAR(100) NOT NULL,
	Telefono VARCHAR(20) NOT NULL,
	Email VARCHAR(255) NOT NULL, 
	Contrasena VARCHAR(255) NOT NULL check (LEN(Contrasena) >= 3),
	Estado BIT NOT NULL,
	FechaAceptacionTerminos DATETIME NULL
)
GO

-- >>> Como te logueas con el email / contraseña, este índice hace que solo exista un único usuario
--	   activo por mail. Pero si borras el usuario (estado = 0) entonces te deja reutilizar el mail.
CREATE UNIQUE INDEX UX_Usuario_Email_Activo
ON Usuario(Email)
WHERE Estado = 1;
GO


CREATE TABLE Cliente
(
	IdUsuario INT FOREIGN KEY REFERENCES Usuario(IdUsuario),
	Cedula VARCHAR(8) NOT NULL CHECK (Cedula NOT LIKE '%[^0-9]%' AND LEN(Cedula) BETWEEN 7 AND 8), 
	PRIMARY KEY (IdUsuario)
)
GO

CREATE TABLE Escribano
(
	IdUsuario INT FOREIGN KEY REFERENCES Usuario(IdUsuario), 
	NumCajaProf VARCHAR(50) NOT NULL,
	DireccionEstudio VARCHAR(200) NOT NULL,
    Pendiente BIT NOT NULL DEFAULT 0,
	PRIMARY KEY (IdUsuario)
)
GO

CREATE TABLE Administrador
(
	IdUsuario INT FOREIGN KEY REFERENCES Usuario(IdUsuario), 
	PRIMARY KEY (IdUsuario)
)
GO


CREATE TABLE Marca
(
	IdMarca INT IDENTITY PRIMARY KEY,
	NombreMarca VARCHAR(50) NOT NULL
)
GO

CREATE TABLE Modelo
(
	IdModelo INT IDENTITY PRIMARY KEY,
	NombreModelo VARCHAR(50) NOT NULL,
	IdMarca INT NOT NULL FOREIGN KEY REFERENCES Marca(IdMarca)
)
GO

create table EstadoPublicacion
(
    IdEstadoPublicacion int not null primary key,
    NombreEstado varchar(20)
)
insert into EstadoPublicacion values
(1, 'Pendiente'),
(2, 'Aprobada'),
(3, 'Rechazada'),
(4, 'Inactiva'),
(5, 'En Tramite'),
(6, 'Vendido')
go

CREATE TABLE Vehiculo
(
	IdVehiculo INT IDENTITY(1,1) PRIMARY KEY,
	Precio DECIMAL(10,2) NOT NULL CHECK (Precio > 0),
	Kilometraje INT NOT NULL CHECK (Kilometraje >= 0),
	Ano INT NOT NULL,
	CajaDeCambios VARCHAR(30) NOT NULL,
	Motorizacion VARCHAR(30) NOT NULL,
	Descripcion VARCHAR(MAX) NOT NULL,
	IdEstadoPublicacion int not null default 1,
	--Ubicacion VARCHAR(100), ---- <<< si son coordenadas, nos conviene guardarlas separadas en 2 columnas de tipo POINT (ahi vemos en sql server el concepto de spatial)
	Latitud DECIMAL(9,6),
	Longitud DECIMAL(9,6),
	IdModelo INT NOT NULL,
	IdUsuarioVendedor INT NOT NULL,

	CONSTRAINT VehiculoModelo FOREIGN KEY (IdModelo) REFERENCES Modelo(IdModelo),
	CONSTRAINT VehiculoUsuario FOREIGN KEY (IdUsuarioVendedor) REFERENCES Cliente(IdUsuario),
    constraint FK_Vehiculo_EstadoPublicacion foreign key (IdEstadoPublicacion) references EstadoPublicacion(IdEstadoPublicacion)
)
GO


CREATE TABLE FotoVehiculo
(
	IdFoto INT IDENTITY(1,1) PRIMARY KEY,
	UrlFoto VARCHAR(MAX) NOT NULL,
	IdVehiculo INT NOT NULL,
	
	CONSTRAINT FK_Vehiculo FOREIGN KEY (IdVehiculo) REFERENCES Vehiculo(IdVehiculo)
)
GO


CREATE TABLE EstadosSolicitudNotarial
(
	IdEstadoSolicitud INT NOT NULL PRIMARY KEY,
	NombreEstado VARCHAR(20)
)
GO

INSERT INTO EstadosSolicitudNotarial VALUES (1, 'Pendiente'),
											(2, 'Aceptada'),
											(3, 'Rechazada'),
											(4, 'Finalizada')
GO


CREATE TABLE SolicitudNotarial
(
	IdSolicitud INT IDENTITY(1,1) PRIMARY KEY,
	FechaSolicitud DATETIME DEFAULT GETDATE(),
	EstadoSolicitud INT NOT NULL,
	IdUsuarioCliente INT NOT NULL,
	IdVehiculo INT NOT NULL,
	
	CONSTRAINT SolicitudEstado FOREIGN KEY (EstadoSolicitud)REFERENCES EstadosSolicitudNotarial(IdEstadoSolicitud),
	CONSTRAINT SolicitudCliente FOREIGN KEY (IdUsuarioCliente) REFERENCES Cliente(IdUsuario),
	CONSTRAINT SolicitudVehiculo FOREIGN KEY (IdVehiculo) REFERENCES Vehiculo(IdVehiculo)
)
GO


CREATE TABLE SolicitudEscribano
(
	IdSolicitud INT NOT NULL,
	IdUsuarioEscribano INT NOT NULL,
	
	PRIMARY KEY (IdSolicitud, IdUsuarioEscribano),
	CONSTRAINT Solicitud FOREIGN KEY (IdSolicitud) REFERENCES SolicitudNotarial(IdSolicitud),
	CONSTRAINT SeEscribano FOREIGN KEY (IdUsuarioEscribano) REFERENCES Escribano(IdUsuario)
)
GO

CREATE TABLE EstadoCompraVenta
(
	IdEstadoCompraVenta INT NOT NULL PRIMARY KEY,
	NombreEstado VARCHAR(20)
)
GO

INSERT INTO EstadoCompraVenta VALUES (1, 'En Proceso'),
									 (2, 'Rechazada'),
									 (3, 'Finalizada')
GO


CREATE TABLE CompraVenta 
(
    IdCompraVenta INT IDENTITY(1,1) PRIMARY KEY,
    FechaInicio DATETIME DEFAULT GETDATE(),
    EstadoCompraVenta INT NOT NULL,
    IdSolicitud INT NOT NULL UNIQUE,

	CONSTRAINT CompraVentaEstado FOREIGN KEY (EstadoCompraVenta)REFERENCES EstadoCompraVenta(IdEstadoCompraVenta),
    CONSTRAINT CompraVentaSolicitud FOREIGN KEY (IdSolicitud) REFERENCES SolicitudNotarial(IdSolicitud)
)
GO




CREATE TABLE Chat 
(
    IdChat INT IDENTITY(1,1) PRIMARY KEY,
    FechaInicio DATETIME DEFAULT GETDATE(),
    IdVehiculo INT NOT NULL,
    CONSTRAINT ChatVehiculo FOREIGN KEY (IdVehiculo) REFERENCES Vehiculo(IdVehiculo)
)
GO

CREATE TABLE ChatParticipante 
(
    IdChat INT NOT NULL,
    IdUsuario INT NOT NULL,
    FechaIngreso DATETIME NOT NULL DEFAULT GETDATE(),-- esto es opcional si queres lo borramos jorge

    CONSTRAINT ParticipanteChat PRIMARY KEY (IdChat, IdUsuario),
	CONSTRAINT FK_Chat FOREIGN KEY (IdChat) REFERENCES Chat(IdChat),
    CONSTRAINT FK_Usuario FOREIGN KEY (IdUsuario) REFERENCES Usuario(IdUsuario)
);

CREATE TABLE Mensaje 
(
    IdMensaje INT IDENTITY(1,1) PRIMARY KEY,
    IdChat INT NOT NULL,
	IdUsuarioEmisor INT NOT NULL,
	Contenido VARCHAR(MAX) NOT NULL,
    FechaHora DATETIME DEFAULT GETDATE(),    
    CONSTRAINT MensajeChat FOREIGN KEY (IdChat) REFERENCES Chat(IdChat),
    CONSTRAINT MensajeUsuario FOREIGN KEY (IdUsuarioEmisor) REFERENCES Usuario(IdUsuario)
)
GO

CREATE TABLE TokenRecuperacion 
(
    IdToken INT IDENTITY(1,1) PRIMARY KEY,
    IdUsuario INT NOT NULL,
    Token VARCHAR(255) NOT NULL,
    FechaCreacion DATETIME NOT NULL DEFAULT GETDATE(),
    FechaExpiracion DATETIME NOT NULL,
    Usado BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_TokenRecuperacion_Usuario FOREIGN KEY (IdUsuario) REFERENCES Usuario(IdUsuario)
);
GO

CREATE TABLE RegistroActividad
(
    IdRegistro int IDENTITY(1,1) primary key,
    FechaHora datetime not null Default GETDATE(),
    IdUsuario int not null,
    TipoAccion varchar(30) not null,
    Detalle varchar(200) null,
    constraint FK_RegistroActividad_Usuario foreign key(IdUsuario) references Usuario(IdUsuario)
);
GO
---------------------- SP-------------------------

-- Login
-- >>> Ya no recibe @Contrasena: el SP solo busca por Email/Estado y devuelve el hash guardado.
--	   La verificacion real del hash (BCrypt) se hace en la capa Logica (LogicaUsuario.Login).
create proc sp_Usuario_Login
@Email varchar(255)
as
begin

    select top 1 U.IdUsuario, U.NombreCompleto, U.Contrasena, U.Estado, U.FechaAceptacionTerminos,
        case
            when A.IdUsuario is not null then 1 -- Admin
            when E.IdUsuario is not null then 2 -- Escribano
            when C.IdUsuario is not null then 3 -- Cliente
        end as IdRol
    from Usuario U
    left join Administrador A on U.IdUsuario = A.IdUsuario
    left join Escribano E on U.IdUsuario = E.IdUsuario
    left join Cliente C on U.IdUsuario = C.IdUsuario
    where U.Email = @Email and (U.Estado = 1 or E.IdUsuario is not null)
    order by U.Estado desc;
end
go

-- Registrar Cliente
-- >>> @Contrasena llega ya hasheado con BCrypt desde la capa Logica (LogicaCliente.Registrar).
-- >>> @FechaAceptacionTerminos se completa con la fecha/hora en que el usuario aceptó los Terminos y Condiciones en el formulario de registro.
create proc sp_Usuario_RegistrarCliente
@NombreCompleto varchar(100),
@Telefono varchar(20),
@Email varchar(255),
@Contrasena varchar(255),
@Cedula varchar(8),
@FechaAceptacionTerminos datetime
as
begin

    begin transaction;
    begin try
        if exists (select 1 from Usuario U
                   left join Escribano E on U.IdUsuario = E.IdUsuario
                   where U.Email = @Email and (U.Estado = 1 or E.IdUsuario is not null))
        begin
            raiserror ('Ya existe una cuenta registrada con ese email.', 16, 1);
        end

        if exists (select 1 from Cliente C
                   inner join Usuario U on C.IdUsuario = U.IdUsuario
                   where C.Cedula = @Cedula and U.Estado = 1)
        begin
            raiserror ('Ya existe un cliente registrado con esa cédula.', 16, 1);
        end

        insert into Usuario (NombreCompleto, Telefono, Email, Contrasena, Estado, FechaAceptacionTerminos)
        values (@NombreCompleto, @Telefono, @Email, @Contrasena, 1, @FechaAceptacionTerminos);
        insert into Cliente (IdUsuario, Cedula) values (SCOPE_IDENTITY(), @Cedula);
        commit;
    end try
    begin catch rollback; throw; end catch
end
go

-- Registrar Escribano (queda Pendiente de aprobación: Estado = 0 y Pendiente = 1).-- >>> @Contrasena llega ya hasheado con BCrypt desde la capa Logica (LogicaEscribano.Registrar).
-- >>> @FechaAceptacionTerminos se completa con la fecha/hora en que el usuario aceptó los Terminos y Condiciones en el formulario de registro.
create proc sp_Usuario_RegistrarEscribano
@NombreCompleto varchar(100),
@Telefono varchar(20),
@Email varchar(255),
@Contrasena varchar(255),
@NumCajaProf varchar(50),
@DireccionEstudio varchar(200),
@FechaAceptacionTerminos datetime
as
begin

    begin transaction;
    begin try
        if exists (select 1 from Usuario U
                   left join Escribano E on U.IdUsuario = E.IdUsuario
                   where U.Email = @Email and (U.Estado = 1 or E.IdUsuario is not null))
        begin
            raiserror ('Ya existe una cuenta registrada con ese email.', 16, 1);
        end

        if exists (select 1 from Escribano where NumCajaProf = @NumCajaProf)
        begin
            raiserror ('Ya existe un escribano registrado con ese número de caja profesional.', 16, 1);
        end

        insert into Escribano (IdUsuario, NumCajaProf, DireccionEstudio, Pendiente)
        values (SCOPE_IDENTITY(), @NumCajaProf, @DireccionEstudio, 1);
        insert into Escribano (IdUsuario, NumCajaProf, DireccionEstudio) 
        values (SCOPE_IDENTITY(), @NumCajaProf, @DireccionEstudio);
        commit;
    end try
    begin catch rollback; throw; end catch
end
go

-- Recuperar contraseña 
create proc sp_Usuario_ExisteEmail
@Email varchar(255)
as
begin

    select count(*) 
    from Usuario
    where Email = @Email
    and Estado = 1
end
go

create proc TokenRecuperacionCrear
@IdUsuario int,
@Token varchar(255),
@FechaExpiracion datetime
as
begin

    insert into TokenRecuperacion (IdUsuario, Token, FechaExpiracion)
    values (@IdUsuario, @Token, @FechaExpiracion);
end
go

create proc TokenRecuperacionObtener
@Token varchar(255)
as
begin

    select IdToken, IdUsuario, Token, FechaCreacion, FechaExpiracion, Usado
    from TokenRecuperacion
    where Token = @Token and Usado = 0 and FechaExpiracion > GETDATE();
end
go

create proc TokenRecuperacionUsado
@IdToken int
as
begin

    update TokenRecuperacion
    set Usado = 1
    where IdToken = @IdToken;
end
go

create proc ObtenerUsuarioxMail
@Email varchar(255)
as
begin

    select U.IdUsuario, U.NombreCompleto, U.Telefono, U.Email, U.Estado, U.FechaAceptacionTerminos,
        case
            when A.IdUsuario is not null then 1
            when E.IdUsuario is not null then 2
            when C.IdUsuario is not null then 3
        end as IdRol
    from Usuario U
    left join Administrador A on U.IdUsuario = A.IdUsuario
    left join Escribano E on U.IdUsuario = E.IdUsuario
    left join Cliente C on U.IdUsuario = C.IdUsuario
    where U.Email = @Email and U.Estado = 1
end
go

-- >>> @NuevaContrasena llega ya hasheado con BCrypt desde la capa Logica (LogicaUsuario.ResetearContrasena).
create proc ActualizarContrasenaUsuario
@IdUsuario int,
@NuevaContrasena varchar(255)
as
begin

    update Usuario set Contrasena = @NuevaContrasena where IdUsuario = @IdUsuario
end
go



create proc sp_Vehiculo_Crear
@Precio decimal(10,2),
@Kilometraje int,
@Ano int,
@Caja varchar(30),
@Motor varchar(30),
@Desc varchar(max),
@Lat decimal(9,6),
@Lon decimal(9,6),
@NombreMarca varchar(50),
@NombreModelo varchar(50),
@IdVendedor int
as
begin
    declare @IdMarca int
    declare @IdModelo int

    select @IdMarca = IdMarca from Marca where NombreMarca = @NombreMarca
    if @IdMarca is null
    begin
        insert into Marca (NombreMarca) values (@NombreMarca)
        set @IdMarca = SCOPE_IDENTITY()
    end

    select @IdModelo = IdModelo from Modelo where NombreModelo = @NombreModelo and IdMarca = @IdMarca
    if @IdModelo is null
    begin
        insert into Modelo (NombreModelo, IdMarca) values (@NombreModelo, @IdMarca)
        set @IdModelo = SCOPE_IDENTITY()
    end

    insert into Vehiculo (Precio, Kilometraje, Ano, CajaDeCambios, Motorizacion, Descripcion, IdEstadoPublicacion, Latitud, Longitud, IdModelo, IdUsuarioVendedor)
    values (@Precio, @Kilometraje, @Ano, @Caja, @Motor, @Desc, 1, @Lat, @Lon, @IdModelo, @IdVendedor);
    
    select SCOPE_IDENTITY() as IdVehiculo;
end
go


-- Listar Vehículos con datos de Marca/Modelo
create proc sp_Vehiculo_Listar
as
begin

    select 
        V.IdVehiculo,
        V.Precio,
        V.Kilometraje,
        V.Ano,
        V.CajaDeCambios,
        V.Motorizacion,
        V.Descripcion,
        V.IdEstadoPublicacion,
        EP.NombreEstado as NombreEstadoPublicacion,
        V.Latitud,
        V.Longitud,

        M.IdModelo,
        M.NombreModelo,

        MA.IdMarca,
        MA.NombreMarca,

        U.IdUsuario,
        U.NombreCompleto,

        isnull(FV.UrlFoto, 'images/sin-foto.jpg') as UrlFoto

    from Vehiculo V

    inner join Modelo M on V.IdModelo = M.IdModelo
    inner join Marca MA on M.IdMarca = MA.IdMarca
    inner join Usuario U on V.IdUsuarioVendedor = U.IdUsuario
    inner join EstadoPublicacion EP on V.IdEstadoPublicacion = EP.IdEstadoPublicacion
    left join FotoVehiculo FV on V.IdVehiculo = FV.IdVehiculo
end
go

--listado para cargar mas
create proc sp_Vehiculo_ListarPublicadosPaginado
    @IdMarca int = null,
    @IdModelo int = null,
    @Ano int = null,
    @OrdenPrecio varchar(4) = null,
    @Pagina int = 1,
    @TamanoPagina int = 12
as
begin
    set nocount on;

    select count(*) as Total
    from Vehiculo V
    inner join Modelo M on V.IdModelo = M.IdModelo
    where V.IdEstadoPublicacion = 2
      and (@IdMarca is null or M.IdMarca = @IdMarca)
      and (@IdModelo is null or V.IdModelo = @IdModelo)
      and (@Ano is null or V.Ano = @Ano);

    select
        V.IdVehiculo,
        V.Precio,
        V.Kilometraje,
        V.Ano,
        V.CajaDeCambios,
        V.Motorizacion,
        V.Descripcion,
        V.IdEstadoPublicacion,
        V.Latitud,
        V.Longitud,
        M.IdModelo,
        M.NombreModelo,
        MA.IdMarca,
        MA.NombreMarca,
        U.IdUsuario,
        U.NombreCompleto,
        isnull((select top 1 F.UrlFoto
                from FotoVehiculo F
                where F.IdVehiculo = V.IdVehiculo
                order by F.IdFoto), 'images/sin-foto.jpg') as UrlFoto
    from Vehiculo V
    inner join Modelo M on V.IdModelo = M.IdModelo
    inner join Marca MA on M.IdMarca = MA.IdMarca
    inner join Usuario U on V.IdUsuarioVendedor = U.IdUsuario
    where V.IdEstadoPublicacion = 2
      and (@IdMarca is null or M.IdMarca = @IdMarca)
      and (@IdModelo is null or V.IdModelo = @IdModelo)
      and (@Ano is null or V.Ano = @Ano)
    order by
        case when @OrdenPrecio = 'asc' then V.Precio end asc,
        case when @OrdenPrecio = 'desc' then V.Precio end desc,
        V.IdVehiculo desc
    offset (@Pagina - 1) * @TamanoPagina rows
    fetch next @TamanoPagina rows only;
end
go

--Listado de filtros para cargar mas
create proc sp_Vehiculo_ListarFiltrosPublicados
as
begin
    set nocount on;

    select distinct
        MA.IdMarca,
        MA.NombreMarca,
        M.IdModelo,
        M.NombreModelo
    from Vehiculo V
    inner join Modelo M on V.IdModelo = M.IdModelo
    inner join Marca MA on M.IdMarca = MA.IdMarca
    where V.IdEstadoPublicacion = 2
    order by MA.NombreMarca, M.NombreModelo;

    select distinct V.Ano
    from Vehiculo V
    where V.IdEstadoPublicacion = 2
    order by V.Ano desc;
end
go

-- Listar Vehículos de un Usuario específico (Mis Vehículos)
create proc sp_Vehiculo_ListarMisVehiculos
@IdUsuario int
as
begin

    select 
        V.IdVehiculo,
        V.Precio,
        V.Kilometraje,
        V.Ano,
        V.CajaDeCambios,
        V.Motorizacion,
        V.Descripcion,
        V.IdEstadoPublicacion,
        EP.NombreEstado as NombreEstadoPublicacion,
        V.Latitud,
        V.Longitud,

        M.IdModelo,
        M.NombreModelo,

        MA.IdMarca,
        MA.NombreMarca,

        U.IdUsuario,
        U.NombreCompleto,
        
        isnull(FV.UrlFoto, 'images/sin-foto.jpg') as UrlFoto

    from Vehiculo V

    inner join Modelo M on V.IdModelo = M.IdModelo
    inner join Marca MA on M.IdMarca = MA.IdMarca
    inner join Usuario U on V.IdUsuarioVendedor = U.IdUsuario
    inner join EstadoPublicacion EP on V.IdEstadoPublicacion = EP.IdEstadoPublicacion
    left join FotoVehiculo FV on V.IdVehiculo = FV.IdVehiculo
    where U.IdUsuario = @IdUsuario

end
go

--Lista de vehiculo(Detalle)
create proc sp_Vehiculo_ObtenerPorId
@IdVehiculo int
as
begin

    select 
        V.IdVehiculo,
        V.Precio,
        V.Kilometraje,
        V.Ano,
        V.CajaDeCambios,
        V.Motorizacion,
        V.Descripcion,
        V.IdEstadoPublicacion,
        EP.NombreEstado as NombreEstadoPublicacion,
        V.Latitud,
        V.Longitud,

        M.IdModelo,
        M.NombreModelo,

        MA.IdMarca,
        MA.NombreMarca,

        U.IdUsuario,
        U.NombreCompleto,
        U.Email,
        U.Telefono,
        C.Cedula,

        isnull(FV.UrlFoto, 'images/sin-foto.jpg') as UrlFoto

    from Vehiculo V
    inner join Modelo M on V.IdModelo = M.IdModelo
    inner join Marca MA on M.IdMarca = MA.IdMarca
    inner join Usuario U on V.IdUsuarioVendedor = U.IdUsuario
    inner join Cliente C on U.IdUsuario = C.IdUsuario
    inner join EstadoPublicacion EP on V.IdEstadoPublicacion = EP.IdEstadoPublicacion
    left join FotoVehiculo FV on V.IdVehiculo = FV.IdVehiculo
    where V.IdVehiculo = @IdVehiculo
end
go

-- Búsqueda por Radio (Geolocalización)
create proc sp_Vehiculo_BuscarGeneral
@LatCli decimal(9,6),
@LonCli decimal(9,6),
@RadioKM int,
@IdMarca int = null,
@PrecioMax decimal(10,2) = null
as
begin

    select 
        V.IdVehiculo,
        V.Precio,
        V.Kilometraje,
        V.Ano,
        V.CajaDeCambios,
        V.Motorizacion,
        V.Descripcion,
        V.IdEstadoPublicacion,
        EP.NombreEstado,
        V.Latitud,
        V.Longitud,

        M.IdModelo,
        M.NombreModelo,

        MA.IdMarca,
        MA.NombreMarca,

        U.IdUsuario,
        U.NombreCompleto,

        (6371 * acos(cos(radians(@LatCli)) * cos(radians(V.Latitud)) * cos(radians(V.Longitud) - radians(@LonCli)) + sin(radians(@LatCli)) * sin(radians(V.Latitud)))) as Distancia

    from Vehiculo V
    inner join Modelo M on V.IdModelo = M.IdModelo
    inner join Marca MA on M.IdMarca = MA.IdMarca
    inner join Usuario U on V.IdUsuarioVendedor = U.IdUsuario
    inner join EstadoPublicacion EP on V.IdEstadoPublicacion = EP.IdEstadoPublicacion

    where V.IdEstadoPublicacion = 2
    and (@IdMarca is null or MA.IdMarca = @IdMarca)
    and (@PrecioMax is null or V.Precio <= @PrecioMax)
    and (6371 * acos(cos(radians(@LatCli)) * cos(radians(V.Latitud)) * cos(radians(V.Longitud) - radians(@LonCli)) + sin(radians(@LatCli)) * sin(radians(V.Latitud)))) <= @RadioKM

    order by Distancia asc;
end
go

-- Obtener o Crear Chat
create proc sp_Chat_Obtener
@IdVehiculo int,
@IdComprador int,
@IdVendedor int
as
begin

    -- Validación: El comprador no puede ser el mismo que el vendedor
    if (@IdComprador = @IdVendedor)
    begin
        raiserror ('No puedes iniciar un chat sobre tu propio vehículo.', 16, 1);
        return;
    end

    declare @IdChat int = (select top 1 CP1.IdChat from ChatParticipante CP1 
                           join ChatParticipante CP2 on CP1.IdChat = CP2.IdChat
                           join Chat C on C.IdChat = CP1.IdChat
                           where CP1.IdUsuario = @IdComprador and CP2.IdUsuario = @IdVendedor and C.IdVehiculo = @IdVehiculo);
    
    if @IdChat is null
    begin
        insert into Chat (IdVehiculo) values (@IdVehiculo); set @IdChat = SCOPE_IDENTITY();
        insert into ChatParticipante (IdChat, IdUsuario) values (@IdChat, @IdComprador), (@IdChat, @IdVendedor);
    end
    
    select @IdChat as IdChat;
end
go

-- ver chats asociados a un vehiculo

create proc sp_Chat_ListarPorVehiculo
@IdVehiculo int
as
begin

    select  C.IdChat,
            C.FechaInicio,
            U.NombreCompleto as NombreComprador,
            (select top 1 Contenido from Mensaje where IdChat = C.IdChat order by FechaHora desc) as UltimoMensaje,
            (select top 1 FechaHora from Mensaje where IdChat = C.IdChat order by FechaHora desc) as FechaUltimoMensaje
    from Chat C
    inner join ChatParticipante CP on C.IdChat = CP.IdChat
    inner join Usuario U on CP.IdUsuario = U.IdUsuario
    inner join Vehiculo V on C.IdVehiculo = V.IdVehiculo
    where C.IdVehiculo = @IdVehiculo
    and U.IdUsuario != V.IdUsuarioVendedor
    order by FechaUltimoMensaje desc
end
go

-- Enviar Mensaje
create proc sp_Mensaje_Enviar
@IdChat int,
@IdEmisor int,
@Texto varchar(max)
as
begin

    -- Validamos que el emisor sea parte de este chat
    if not exists (select 1 from ChatParticipante where IdChat = @IdChat and IdUsuario = @IdEmisor)
    begin
        raiserror ('No tienes permiso para enviar mensajes en este chat.', 16, 1);
        return;
    end

    insert into Mensaje (IdChat, IdUsuarioEmisor, Contenido) 
    values (@IdChat, @IdEmisor, @Texto);
end
go

-- Obtener chats de un usuario

create proc sp_ListarChatPorUsuario
@IdUsuario int
as
begin
    select
        C.IdChat,
        C.FechaInicio,
        V.IdVehiculo,
        V.Ano,
        M.IdModelo,
        M.NombreModelo,
        MA.IdMarca,
        MA.NombreMarca,
        U.NombreCompleto as NombreOtroUsuario,
        (select top 1 Contenido from Mensaje where IdChat = C.IdChat order by FechaHora desc) as UltimoMensaje,
        (select top 1 FechaHora from Mensaje where IdChat = C.IdChat order by FechaHora desc) as FechaUltimoMensaje
    from Chat C
    inner join ChatParticipante P1 on C.IdChat = P1.IdChat and P1.IdUsuario = @IdUsuario
    inner join ChatParticipante P2 on C.IdChat = P2.Idchat and P2.IdUsuario != @IdUsuario
    inner join Usuario U on P2.IdUsuario = U.IdUsuario
    inner join Vehiculo V on C.IdVehiculo = V.IdVehiculo
    inner join Modelo M on V.IdModelo = M.IdModelo
    inner join Marca MA on M.IdMarca = MA.IdMarca
    where V.IdUsuarioVendedor != @IdUsuario
    order by FechaUltimoMensaje desc
end
go

-- obtener los mensajes de un chat

create proc sp_Obtener_Mensajes_Chat
@IdChat int,
@IdUsuario int
as
begin
    select
        M.IdMensaje,
        M.IdChat,
        M.IdUsuarioEmisor,
        U.NombreCompleto as NombreEmisor,
        M.Contenido,
        M.FechaHora
    from Mensaje M
    inner join Usuario U on M.IdUsuarioEmisor = U.IdUsuario
    where M.IdChat = @IdChat and exists (select 1 from ChatParticipante where IdChat = @IdChat and IdUsuario = @IdUsuario)
    order by M.FechaHora asc
end
go


-- Solicitar Escribano
create proc sp_Notarial_CrearSolicitud
@IdCliente int,
@IdVehiculo int,
@IdEscribano int
as
begin

    insert into SolicitudNotarial (EstadoSolicitud, IdUsuarioCliente, IdVehiculo) values (1, @IdCliente, @IdVehiculo);
    insert into SolicitudEscribano (IdSolicitud, IdUsuarioEscribano) values (SCOPE_IDENTITY(), @IdEscribano);
end
go

-- Lista las CompraVentas asociadas a las Solicitudes de un Escribano
create proc sp_CompraVenta_ListarPorEscribano
@IdEscribano int
as
begin

    select
        CV.IdCompraVenta,
        CV.FechaInicio,
        CV.EstadoCompraVenta,
        ECV.NombreEstado,
        CV.IdSolicitud

    from CompraVenta CV
    join EstadoCompraVenta ECV on CV.EstadoCompraVenta = ECV.IdEstadoCompraVenta
    join SolicitudEscribano SE on CV.IdSolicitud = SE.IdSolicitud
    where SE.IdUsuarioEscribano = @IdEscribano
end
go

-- Cambia el estado de una CompraVenta (Finalizada o Rechazada), sin afectar el estado de la Solicitud Notarial asociada
create proc sp_CompraVenta_CambiarEstado
@IdCompraVenta int,
@IdEstadoCompraVenta int,
@IdEscribano int
as
begin

    begin transaction;
    begin try
        --vemos que la solicitud sea del mismo escribano que esta logueado
        if not exists (
            select 1 
            from CompraVenta CV
            inner join SolicitudEscribano SE on CV.IdSolicitud = SE.IdSolicitud
            where CV.IdCompraVenta = @IdCompraVenta and SE.IdUsuarioEscribano = @IdEscribano
        )
        begin
            raiserror ('No tienes permiso para gestionar esta compraventa.', 16, 1);
        end

        -- verificamos que este en proceso
        if not exists (select 1 from CompraVenta where IdCompraVenta = @IdCompraVenta and EstadoCompraVenta = 1)
        begin
            raiserror ('La compraventa no se encuentra en un estado válido para ser modificada.', 16, 1);
        end

        update CompraVenta set EstadoCompraVenta = @IdEstadoCompraVenta where IdCompraVenta = @IdCompraVenta;

        declare @IdV int = (
            select V.IdVehiculo 
            from CompraVenta CV
            inner join SolicitudNotarial SN on CV.IdSolicitud = SN.IdSolicitud
            inner join Vehiculo V on SN.IdVehiculo = V.IdVehiculo
            where CV.IdCompraVenta = @IdCompraVenta
        );

        declare @IdS int = (select IdSolicitud from CompraVenta where IdCompraVenta = @IdCompraVenta);

        if @IdEstadoCompraVenta = 3 -- Finalizada
        begin
            update Vehiculo set IdEstadoPublicacion = 6 where IdVehiculo = @IdV;
            update SolicitudNotarial set EstadoSolicitud = 4 where IdSolicitud = @IdS;
        end
        else if @IdEstadoCompraVenta = 2 -- Rechazada
        begin
            update Vehiculo set IdEstadoPublicacion = 2 where IdVehiculo = @IdV;
            update SolicitudNotarial set EstadoSolicitud = 3 where IdSolicitud = @IdS;
        end

        commit transaction;
    end try
    begin catch
        if @@TRANCOUNT > 0 rollback transaction;
        throw;
    end catch
end
go

-- Aceptar Solicitud (solo el escribano asignado; rechaza automáticamente las demás solicitudes pendientes del mismo vehículo)
create proc sp_Notarial_Aceptar
@IdSolicitud int,
@IdEscribano int
as
begin

    begin transaction;
    begin try
        if not exists (select 1 from SolicitudEscribano where IdSolicitud = @IdSolicitud and IdUsuarioEscribano = @IdEscribano)
        begin
            raiserror ('No tienes permiso para aceptar esta solicitud.', 16, 1);
        end

        if not exists (select 1 from SolicitudNotarial where IdSolicitud = @IdSolicitud and EstadoSolicitud = 1)
        begin
            raiserror ('La solicitud no se encuentra en un estado válido para ser aceptada.', 16, 1);
        end

        declare @IdV int = (select IdVehiculo from SolicitudNotarial where IdSolicitud = @IdSolicitud);

        update SolicitudNotarial set EstadoSolicitud = 2 where IdSolicitud = @IdSolicitud;
        update SolicitudNotarial set EstadoSolicitud = 3 where IdVehiculo = @IdV and EstadoSolicitud = 1 and IdSolicitud <> @IdSolicitud;
        insert into CompraVenta (EstadoCompraVenta, IdSolicitud) values (1, @IdSolicitud);
        update Vehiculo set IdEstadoPublicacion = 5 where IdVehiculo = @IdV;

        commit transaction;
    end try
    begin catch
        if @@TRANCOUNT > 0 rollback transaction;
        throw;
    end catch
end
go

-- Rechazar Solicitud (solo el escribano asignado)
create proc sp_Notarial_Rechazar
@IdSolicitud int,
@IdEscribano int
as
begin

    if not exists (select 1 from SolicitudEscribano where IdSolicitud = @IdSolicitud and IdUsuarioEscribano = @IdEscribano)
    begin
        raiserror ('No tienes permiso para rechazar esta solicitud.', 16, 1);
        return;
    end

    if not exists (select 1 from SolicitudNotarial where IdSolicitud = @IdSolicitud and EstadoSolicitud = 1)
    begin
        raiserror ('La solicitud no se encuentra en un estado válido para ser rechazada.', 16, 1);
        return;
    end

    update SolicitudNotarial set EstadoSolicitud = 3 where IdSolicitud = @IdSolicitud;
end
go

-- Obtener el detalle completo de una Solicitud (vehículo + cliente + escribano asignado)
create proc sp_Notarial_ObtenerPorId
@IdSolicitud int
as
begin

    select
        S.IdSolicitud,
        S.FechaSolicitud,
        S.EstadoSolicitud,
        ES.NombreEstado,

        V.IdVehiculo,
        V.Precio,
        V.Kilometraje,
        V.Ano,
        V.CajaDeCambios,
        V.Motorizacion,
        V.Descripcion,
        V.IdEstadoPublicacion,
        EP.NombreEstado as NombreEstadoPublicacion,
        V.Latitud,
        V.Longitud,

        M.IdModelo,
        M.NombreModelo,

        MA.IdMarca,
        MA.NombreMarca,

        UV.IdUsuario as IdVendedor,
        UV.NombreCompleto as NombreVendedor,
        UV.Telefono as TelefonoVendedor,
        UV.Email as EmailVendedor,
        CV.Cedula as CedulaVendedor,

        UC.IdUsuario as IdCliente,
        UC.NombreCompleto as NombreCliente,
        UC.Telefono as TelefonoCliente,
        UC.Email as EmailCliente,
        C.Cedula,

        UE.IdUsuario as IdEscribano,
        UE.NombreCompleto as NombreEscribano,
        UE.Telefono as TelefonoEscribano,
        UE.Email as EmailEscribano,
        E.NumCajaProf,
        E.DireccionEstudio

    from SolicitudNotarial S
    join EstadosSolicitudNotarial ES on S.EstadoSolicitud = ES.IdEstadoSolicitud
    join Vehiculo V on S.IdVehiculo = V.IdVehiculo
    join Modelo M on V.IdModelo = M.IdModelo
    join Marca MA on M.IdMarca = MA.IdMarca
    join Cliente CV on V.IdUsuarioVendedor = CV.IdUsuario
    join Usuario UV on CV.IdUsuario = UV.IdUsuario
    join Cliente C on S.IdUsuarioCliente = C.IdUsuario
    join Usuario UC on C.IdUsuario = UC.IdUsuario
    join SolicitudEscribano SE on S.IdSolicitud = SE.IdSolicitud
    join Escribano E on SE.IdUsuarioEscribano = E.IdUsuario
    join Usuario UE on E.IdUsuario = UE.IdUsuario
    join EstadoPublicacion EP on V.IdEstadoPublicacion = EP.IdEstadoPublicacion
    where S.IdSolicitud = @IdSolicitud;
end
go

-- Listar las Solicitudes de un Cliente (para "Mis Solicitudes")
create proc sp_Notarial_ListarPorCliente
@IdCliente int
as
begin

    select
        S.IdSolicitud,
        S.FechaSolicitud,
        S.EstadoSolicitud,
        ES.NombreEstado,

        V.IdVehiculo,
        V.Precio,
        V.Kilometraje,
        V.Ano,
        V.CajaDeCambios,
        V.Motorizacion,
        V.Descripcion,
        V.IdEstadoPublicacion,
        EP.NombreEstado as NombreEstadoPublicacion,
        V.Latitud,
        V.Longitud,

        M.IdModelo,
        M.NombreModelo,

        MA.IdMarca,
        MA.NombreMarca,

        UV.IdUsuario as IdVendedor,
        UV.NombreCompleto as NombreVendedor,
        UV.Telefono as TelefonoVendedor,
        UV.Email as EmailVendedor,
        CV.Cedula as CedulaVendedor,

        UE.IdUsuario as IdEscribano,
        UE.NombreCompleto as NombreEscribano,
        UE.Telefono as TelefonoEscribano,
        UE.Email as EmailEscribano,
        E.NumCajaProf,
        E.DireccionEstudio

    from SolicitudNotarial S
    join EstadosSolicitudNotarial ES on S.EstadoSolicitud = ES.IdEstadoSolicitud
    join Vehiculo V on S.IdVehiculo = V.IdVehiculo
    join Modelo M on V.IdModelo = M.IdModelo
    join Marca MA on M.IdMarca = MA.IdMarca
    join Cliente CV on V.IdUsuarioVendedor = CV.IdUsuario
    join Usuario UV on CV.IdUsuario = UV.IdUsuario
    join SolicitudEscribano SE on S.IdSolicitud = SE.IdSolicitud
    join Escribano E on SE.IdUsuarioEscribano = E.IdUsuario
    join Usuario UE on E.IdUsuario = UE.IdUsuario
    join EstadoPublicacion EP on V.IdEstadoPublicacion = EP.IdEstadoPublicacion
    where S.IdUsuarioCliente = @IdCliente
    order by S.FechaSolicitud desc;
end
go

-- Listar las Solicitudes asignadas a un Escribano (para "Solicitudes Pendientes")
create proc sp_Notarial_ListarPorEscribano
@IdEscribano int
as
begin

    select
        S.IdSolicitud,
        S.FechaSolicitud,
        S.EstadoSolicitud,
        ES.NombreEstado,

        V.IdVehiculo,
        V.Precio,
        V.Kilometraje,
        V.Ano,
        V.CajaDeCambios,
        V.Motorizacion,
        V.Descripcion,
        V.IdEstadoPublicacion,
        EP.NombreEstado as NombreEstadoPublicacion,
        V.Latitud,
        V.Longitud,

        M.IdModelo,
        M.NombreModelo,

        MA.IdMarca,
        MA.NombreMarca,

        UV.IdUsuario as IdVendedor,
        UV.NombreCompleto as NombreVendedor,
        UV.Telefono as TelefonoVendedor,
        UV.Email as EmailVendedor,
        CV.Cedula as CedulaVendedor,

        UC.IdUsuario as IdCliente,
        UC.NombreCompleto as NombreCliente,
        UC.Telefono as TelefonoCliente,
        UC.Email as EmailCliente,
        C.Cedula

    from SolicitudNotarial S
    join EstadosSolicitudNotarial ES on S.EstadoSolicitud = ES.IdEstadoSolicitud
    join Vehiculo V on S.IdVehiculo = V.IdVehiculo
    join Modelo M on V.IdModelo = M.IdModelo
    join Marca MA on M.IdMarca = MA.IdMarca
    join Cliente CV on V.IdUsuarioVendedor = CV.IdUsuario
    join Usuario UV on CV.IdUsuario = UV.IdUsuario
    join Cliente C on S.IdUsuarioCliente = C.IdUsuario
    join Usuario UC on C.IdUsuario = UC.IdUsuario
    join SolicitudEscribano SE on S.IdSolicitud = SE.IdSolicitud
    join EstadoPublicacion EP on V.IdEstadoPublicacion = EP.IdEstadoPublicacion
    where SE.IdUsuarioEscribano = @IdEscribano
    order by S.FechaSolicitud desc;
end
go

-- vamos a chequear por si hay una solicitud en un vehiculo, impedimento para cambiarle el estado
create proc sp_SolicitudNotarial_ListarPorVehiculo
@IdVehiculo int
as
begin
    select 
        SN.IdSolicitud,
        SN.EstadoSolicitud,
        SN.FechaSolicitud,
        SN.IdVehiculo
    from SolicitudNotarial SN
    where SN.IdVehiculo = @IdVehiculo
    and SN.EstadoSolicitud in (1, 2)
end
go

-- listado de todas las solicitudes que tengan mas de un dia de antiguedad sin accion del escribano
create proc sp_SolicitudNotarial_ListarPendientesVencidas
as
begin

    select
            SN.IdSolicitud,
            SN.FechaSolicitud,
            U_ESC.NombreCompleto as NombreEscribano,
            U_CLI.NombreCompleto as NombreCliente,
            MA.NombreMarca,
            M.NombreModelo
    from SolicitudNotarial SN
    inner join SolicitudEscribano SE on SN.IdSolicitud = SE.IdSolicitud
    inner join Usuario U_ESC on SE.IdUsuarioEscribano = U_ESC.IdUsuario
    inner join Usuario U_CLI on SN.IdUsuarioCliente = U_CLI.IdUsuario
    inner join Vehiculo V on SN.IdVehiculo = V.IdVehiculo
    inner join Modelo M on V.IdModelo = M.IdModelo
    inner join Marca MA on M.IdMarca = MA.IdMarca
    where SN.EstadoSolicitud = 1
    and DATEDIFF(hour, SN.FechaSolicitud, GETDATE()) >= 24
end
go


-- Moderar Publicación
create proc sp_Vehiculo_CambiarEstado
@Id int,
@IdEstadoPublicacion int
as
begin
    update Vehiculo set IdEstadoPublicacion = @IdEstadoPublicacion where IdVehiculo = @Id
end
go

-- Activar/Inactivar Usuario
create proc sp_Admin_SetEstadoUsuario
@Id int,
@Estado bit
as
begin

    update Usuario set Estado = @Estado where IdUsuario = @Id
end
go

--listar administradores activos
create proc sp_Admin_ListarAdministradores
as
begin
    select
            U.IdUsuario,
            U.NombreCompleto,
            U.Email
    from Administrador A
    inner join Usuario U on A.IdUsuario = U.IdUsuario
    where U.Estado = 1
end
go

-- Marcas (Alta y Modificación)
create proc sp_Marca_Guardar
@IdMarca int = 0, -- Si es 0 inserta, si es > 0 actualiza
@NombreMarca varchar(50)
as
begin

    if @IdMarca = 0
        insert into Marca (NombreMarca) values (@NombreMarca);
    else
        update Marca set NombreMarca = @NombreMarca where IdMarca = @IdMarca;
end
go

-- Modelos (Alta y Modificación)
create proc sp_Modelo_Guardar
@IdModelo int = 0,
@NombreModelo varchar(50),
@IdMarca int
as
begin

    if @IdModelo = 0
        insert into Modelo (NombreModelo, IdMarca) values (@NombreModelo, @IdMarca);
    else
        update Modelo set NombreModelo = @NombreModelo, IdMarca = @IdMarca where IdModelo = @IdModelo;
end
go

-- Modificar datos básicos de Usuario
create proc sp_Usuario_ActualizarPerfil
@IdUsuario int,
@NombreCompleto varchar(100),
@Telefono varchar(20),
@Email varchar(255)
as
begin

    update Usuario 
    set NombreCompleto = @NombreCompleto, 
        Telefono = @Telefono, 
        Email = @Email
    where IdUsuario = @IdUsuario;
end
go

-- Modificar datos específicos del Escribano
create proc sp_Escribano_ActualizarDatos
@IdUsuario int,
@NumCajaProf varchar(50),
@DireccionEstudio varchar(200)
as
begin

    update Escribano
    set NumCajaProf = @NumCajaProf,
        DireccionEstudio = @DireccionEstudio
    where IdUsuario = @IdUsuario;
end
go

-- Obtener Cliente por Id (para Gestionar Perfil)
create proc sp_Cliente_ObtenerPorId
@IdUsuario int
as
begin

    select U.IdUsuario, U.NombreCompleto, U.Telefono, U.Email, U.Estado, U.FechaAceptacionTerminos, C.Cedula
    from Usuario U
    inner join Cliente C on U.IdUsuario = C.IdUsuario
    where U.IdUsuario = @IdUsuario;
end
go

-- Obtener Escribano por Id (para Gestionar Perfil)
create proc sp_Escribano_ObtenerPorId
@IdUsuario int
as
begin

    select U.IdUsuario, U.NombreCompleto, U.Telefono, U.Email, U.Estado, U.FechaAceptacionTerminos, E.NumCajaProf, E.DireccionEstudio, E.Pendiente
    from Usuario U
    inner join Escribano E on U.IdUsuario = E.IdUsuario
    where U.IdUsuario = @IdUsuario;
end
go

-- Modificar Vehículo (Marca, Modelo, Año, Caja, Motor, Precio, Km, Descripción; bloqueado si hay venta en curso)
create proc sp_Vehiculo_Modificar
@IdVehiculo int,
@Precio decimal(10,2),
@Kilometraje int,
@Ano int,
@Caja varchar(30),
@Motor varchar(30),
@Desc varchar(max),
@NombreMarca varchar(50),
@NombreModelo varchar(50),
@Lat decimal(9,6) = null,
@Lon decimal(9,6) = null
as
begin

    -- Verificamos que no haya una solicitud notarial activa/aceptada
    if exists (select 1 from SolicitudNotarial where IdVehiculo = @IdVehiculo and EstadoSolicitud in (1, 2))
    begin
        raiserror ('No se puede modificar un vehículo con un proceso de venta en curso.', 16, 1);
        return;
    end

    declare @IdMarcaActual int;
    declare @IdModeloActual int;

    -- Buscamos si la marca ya existe (evitamos duplicados)
    select @IdMarcaActual = IdMarca from Marca where NombreMarca = @NombreMarca;
    if (@IdMarcaActual is null)
    begin
        insert into Marca (NombreMarca) values (@NombreMarca);
        set @IdMarcaActual = SCOPE_IDENTITY();
    end

    -- Buscamos si el modelo ya existe para esa marca específica
    select @IdModeloActual = IdModelo from Modelo where NombreModelo = @NombreModelo and IdMarca = @IdMarcaActual;
    if (@IdModeloActual is null)
    begin
        insert into Modelo (NombreModelo, IdMarca) values (@NombreModelo, @IdMarcaActual);
        set @IdModeloActual = SCOPE_IDENTITY();
    end

    update Vehiculo
    set Precio = @Precio,
        Kilometraje = @Kilometraje,
        Ano = @Ano,
        CajaDeCambios = @Caja,
        Motorizacion = @Motor,
        Descripcion = @Desc,
        IdModelo = @IdModeloActual,
        Latitud = @Lat,
        Longitud = @Lon
    where IdVehiculo = @IdVehiculo;
end
go

-- Inactivar Publicación (Baja Lógica)
--create proc sp_Vehiculo_Inactivar
--@IdVehiculo int
--as
--begin

--    update Vehiculo set IdEstadoPublicacion = 4 where IdVehiculo = @IdVehiculo;
--end
--go

--create proc sp_Vehiculo_Activar
--@IdVehiculo int
--as
--begin

--    update Vehiculo set IdEstadoPublicacion = 2 where IdVehiculo = @IdVehiculo;
--end
--go


-- Obtener un Vehículo completo con sus fotos
create proc sp_Vehiculo_ObtenerDetalle
@IdVehiculo int
as
begin

    select 
        V.IdVehiculo,
        V.Precio,
        V.Kilometraje,
        V.Ano,
        V.CajaDeCambios,
        V.Motorizacion,
        V.Descripcion,
        V.IdEstadoPublicacion,
        EP.NombreEstado as NombreEstadoPublicacion,
        V.Latitud,
        V.Longitud,
        V.IdModelo,
        V.IdUsuarioVendedor,
        M.NombreModelo,
        MA.NombreMarca
    from Vehiculo V
    join Modelo M on V.IdModelo = M.IdModelo
    join Marca MA on M.IdMarca = MA.IdMarca
    join EstadoPublicacion EP on V.IdEstadoPublicacion = EP.IdEstadoPublicacion
    where V.IdVehiculo = @IdVehiculo;

    select UrlFoto from FotoVehiculo where IdVehiculo = @IdVehiculo;
end
go

-- Listar Escribanos aprobados (Para que el cliente elija uno)
create proc sp_Escribano_ListarActivos
as
begin

    select U.IdUsuario, U.NombreCompleto, E.DireccionEstudio, E.NumCajaProf
    from Usuario U
    join Escribano E on U.IdUsuario = E.IdUsuario
    where U.Estado = 1;
end
go

-- Listar todos los Clientes (Administrador)
create proc sp_Cliente_ListarTodos
as
begin

    select U.IdUsuario, U.NombreCompleto, U.Telefono, U.Email, U.Estado, U.FechaAceptacionTerminos, C.Cedula
    from Usuario U
    join Cliente C on U.IdUsuario = C.IdUsuario
    order by U.NombreCompleto asc;
end
go

-- Listar todos los Escribanos (Administrador)
create proc sp_Escribano_ListarTodos
as
begin

    select U.IdUsuario, U.NombreCompleto, U.Telefono, U.Email, U.Estado, U.FechaAceptacionTerminos, E.NumCajaProf, E.DireccionEstudio, E.Pendiente
    from Usuario U
    join Escribano E on U.IdUsuario = E.IdUsuario
    order by U.NombreCompleto asc;
end
go

-- Aprobar un Escribano Pendiente: queda Activo y deja de estar Pendiente
create proc sp_Escribano_Aprobar
@IdUsuario int
as
begin

    begin transaction;
    begin try
        -- primero Usuario (mientras todavia es Pendiente), despues Escribano
        update U set U.Estado = 1
        from Usuario U
        inner join Escribano E on E.IdUsuario = U.IdUsuario
        where U.IdUsuario = @IdUsuario and E.Pendiente = 1;

        update Escribano set Pendiente = 0 where IdUsuario = @IdUsuario;
        commit transaction;
    end try
    begin catch
        if @@TRANCOUNT > 0 rollback transaction;
        throw;
    end catch
end
go

-- Rechazar un Escribano Pendiente: deja de ser Pendiente y queda Inactivo (Estado ya era 0)
create proc sp_Escribano_Rechazar
@IdUsuario int
as
begin

    update Escribano set Pendiente = 0 where IdUsuario = @IdUsuario and Pendiente = 1;
end
go

-- Vehículos activos de un Cliente
create proc sp_Cliente_TieneVehiculosActivos
@IdUsuario int
as
begin

    select count(*)
    from Vehiculo
    where IdUsuarioVendedor = @IdUsuario
    and IdEstadoPublicacion in (1, 2, 5);
end
go

-- Operaciones en curso de un Cliente
create proc sp_Cliente_TieneOperacionesEnCurso
@IdUsuario int
as
begin

    select count(*)
    from SolicitudNotarial S
    inner join Vehiculo V on S.IdVehiculo = V.IdVehiculo
    left join CompraVenta CV on S.IdSolicitud = CV.IdSolicitud
    where (S.IdUsuarioCliente = @IdUsuario or V.IdUsuarioVendedor = @IdUsuario)
    and (S.EstadoSolicitud = 1 or CV.EstadoCompraVenta = 1);
end
go

-- Operaciones en curso de un Escribano
create proc sp_Escribano_TieneOperacionesEnCurso
@IdUsuario int
as
begin

    select count(*)
    from SolicitudEscribano SE
    inner join SolicitudNotarial S on SE.IdSolicitud = S.IdSolicitud
    left join CompraVenta CV on S.IdSolicitud = CV.IdSolicitud
    where SE.IdUsuarioEscribano = @IdUsuario
    and (S.EstadoSolicitud = 1 or CV.EstadoCompraVenta = 1);
end
go

-- Verificar Cédula de un Cliente activo
create proc sp_Cliente_ExisteCedulaActiva
@Cedula varchar(8)
as
begin

    select count(*)
    from Cliente C
    inner join Usuario U on C.IdUsuario = U.IdUsuario
    where C.Cedula = @Cedula
    and U.Estado = 1;
end
go

create proc sp_RegistroActividad_Crear
@IdUsuario int,
@TipoAccion varchar(30),
@Detalle varchar(200)
as
begin
    insert into RegistroActividad(IdUsuario, TipoAccion, Detalle) values (@IdUsuario, @TipoAccion, @Detalle);
end
go

-- Estadisticas

create proc sp_Estadisticas_Conteos
as
begin
    select
            (select COUNT(*) from Vehiculo where IdEstadoPublicacion = 1) as CantPendientes,
            (select COUNT(*) from Vehiculo where IdEstadoPublicacion = 2) as CantAprobadas,
            (select COUNT(*) from Vehiculo where IdEstadoPublicacion = 3) as CantRechazadas,
            (select COUNT(*) from Vehiculo where IdEstadoPublicacion = 4) as CantInactivas,
            (select COUNT(*) from Vehiculo where IdEstadoPublicacion = 5) as CantEnTramite,
            (select COUNT(*) from Vehiculo where IdEstadoPublicacion = 6) as CantVendidas,
            (select COUNT(*) from Cliente C inner join Usuario U on C.IdUsuario = U.IdUsuario where U.Estado = 1) as CantClientesActivos,
            (select COUNT(*) from Escribano E inner join Usuario U on E.IdUsuario = U.IdUsuario where U.Estado = 1) as CantEscribanosActivos,
            (select COUNT(*) from CompraVenta where EstadoCompraVenta = 3) as CantCompraVentasFinalizadas,
            (select COUNT(*) from SolicitudNotarial where EstadoSolicitud = 1 and DATEDIFF(hour, FechaSolicitud, GETDATE()) >= 24) as CantSolicitudesPendientesVencidas
end
go

create proc sp_Estadisticas_ComprasPorMes
as
begin
    select YEAR(FechaInicio) as Anio, MONTH(FechaInicio) as Mes, COUNT(*) as Cantidad
    from CompraVenta
    where FechaInicio >= DATEADD(month, -11, DATEADD(day, 1-DAY(GETDATE()), CAST(GETDATE() as date)))
    group by YEAR(FechaInicio), MONTH(FechaInicio)
    order by Anio, Mes
end
go

create proc sp_Estadisticas_MarcasMasPublicadas
as
begin
    select top 10 MA.NombreMarca, COUNT(*) as Cantidad
    from Vehiculo V
    inner join Modelo M on V.IdModelo = M.IdModelo
    inner join Marca MA on M.IdMarca = MA.IdMarca
    group by MA.NombreMarca
    order by Cantidad desc
end
go

create proc sp_Estadisticas_ModelosVendidosPorMarca
as
begin
    select MA.NombreMarca, M.NombreModelo, COUNT(*) as Cantidad
    from Vehiculo V
    inner join Modelo M on V.IdModelo = M.IdModelo
    inner join Marca MA on M.IdMarca = MA.IdMarca
    where V.IdEstadoPublicacion = 6
    group by MA.NombreMarca, M.NombreModelo
    order by MA.NombreMarca, Cantidad desc
end
go

-- Índice para la búsqueda por ubicación (Latitud/Longitud) y estado de publicación
CREATE INDEX IX_Vehiculo_Ubicacion_Publicado ON Vehiculo (IdEstadoPublicacion, Latitud, Longitud);

-- Índice para filtrar por precio rápidamente
CREATE INDEX IX_Vehiculo_Precio ON Vehiculo (Precio) WHERE IdEstadoPublicacion = 2;

-- Índice en la tabla Usuario para el Login (Email es lo que más se busca)
CREATE UNIQUE INDEX IX_Usuario_Email ON Usuario (Email) WHERE Estado = 1;

-- Índice para los mensajes de chat (para que el historial cargue rápido)
CREATE INDEX IX_Mensaje_Chat ON Mensaje (IdChat, FechaHora);


---------------------------------
-- DATOS DE PRUEBA
---------------------------------

-- >>> Las contraseñas de los datos de prueba estan hasheadas con BCrypt (BCrypt.Net-Next),
--	   con el mismo algoritmo que usa la capa Logica al registrar o resetear una contraseña real.
--	   La contraseña en texto plano de cada usuario de prueba se indica en el comentario de cada INSERT.

-- =========================
-- USUARIOS
-- =========================

-- ADMIN
-- contraseña en texto plano: admin123
INSERT INTO Usuario (NombreCompleto, Telefono, Email, Contrasena, Estado, FechaAceptacionTerminos)
VALUES ('Administrador General', '099111111', 'admin@jmcars.com', '$2a$11$RnZq9IMIumUFyCbX.jJiNOzpResv2DDHS8qIAeKbNzLd1.hG8Z1Eq', 1, GETDATE())

INSERT INTO Administrador VALUES (SCOPE_IDENTITY())
GO


-- CLIENTES
-- contraseña en texto plano: juan123
INSERT INTO Usuario (NombreCompleto, Telefono, Email, Contrasena, Estado, FechaAceptacionTerminos)
VALUES ('Juan Perez', '099222222', 'juan@gmail.com', '$2a$11$f3Z36OTiTXCp3uNvdGTn/.u4/l1a.Z4A07QOEDt4xRFvmltxFjMy6', 1, GETDATE())

INSERT INTO Cliente VALUES (SCOPE_IDENTITY(), '45678901')
GO

-- contraseña en texto plano: maria123
INSERT INTO Usuario (NombreCompleto, Telefono, Email, Contrasena, Estado, FechaAceptacionTerminos)
VALUES ('Maria Rodriguez', '099333333', 'maria@gmail.com', '$2a$11$X0P55g8U.n62nmY382g2Mevc/PYUy9QfOZRc5SH0NRcvrvpbSTFEW', 1, GETDATE())

INSERT INTO Cliente VALUES (SCOPE_IDENTITY(), '47896521')
GO

-- contraseña en texto plano: carlos123
INSERT INTO Usuario (NombreCompleto, Telefono, Email, Contrasena, Estado, FechaAceptacionTerminos)
VALUES ('Carlos Lopez', '099444444', 'carlos@gmail.com', '$2a$11$f00kcEXB1qQuvreMtcdU8OFNpzWL.KHzyQNJnCoz835fpWJ7B/6f2', 1, GETDATE())

INSERT INTO Cliente VALUES (SCOPE_IDENTITY(), '51234789')
GO

-- contraseña en texto plano: ana123
INSERT INTO Usuario (NombreCompleto, Telefono, Email, Contrasena, Estado, FechaAceptacionTerminos) VALUES ('Ana Silva','099555001','ana@gmail.com','$2a$11$gBCgqfKmQddhfbXMRGshMe4nF69Mk9a7jrHd.D/y9u.GKSU/X.Ve.',1, GETDATE())
INSERT INTO Cliente VALUES (SCOPE_IDENTITY(),'52345671')
GO

-- contraseña en texto plano: pedro123
INSERT INTO Usuario (NombreCompleto, Telefono, Email, Contrasena, Estado, FechaAceptacionTerminos) VALUES ('Pedro Gomez','099555002','pedro@gmail.com','$2a$11$goZSAVgW6V3v0Bg1znpb8.uAqZE6NyQhepL.ApLB8XknTIB.iFCbS',1, GETDATE())
INSERT INTO Cliente VALUES (SCOPE_IDENTITY(),'52345672')
GO

-- contraseña en texto plano: lucia123
INSERT INTO Usuario (NombreCompleto, Telefono, Email, Contrasena, Estado, FechaAceptacionTerminos) VALUES ('Lucia Torres','099555003','lucia@gmail.com','$2a$11$2PboZShybaCIs7ScvEB1le5ZjwsumR0Kubxuq5cNRSuatDmCp3Koy',1, GETDATE())
INSERT INTO Cliente VALUES (SCOPE_IDENTITY(),'52345673')
GO

-- contraseña en texto plano: martin123
INSERT INTO Usuario (NombreCompleto, Telefono, Email, Contrasena, Estado, FechaAceptacionTerminos) VALUES ('Martin Suarez','099555004','martin@gmail.com','$2a$11$oeCrp9oFsWt6k3opcbaL4uSPAvWsIPrWx8evwWkvQ5tohrOag9Lv.',1, GETDATE())
INSERT INTO Cliente VALUES (SCOPE_IDENTITY(),'52345674')
GO

-- contraseña en texto plano: vale123
INSERT INTO Usuario (NombreCompleto, Telefono, Email, Contrasena, Estado, FechaAceptacionTerminos) VALUES ('Valentina Castro','099555005','vale@gmail.com','$2a$11$ax4Gx8F/HqL5SJcnU6Q8QeRSq2THhwPVo87FVoVI0P79l3DGMOEma',1, GETDATE())
INSERT INTO Cliente VALUES (SCOPE_IDENTITY(),'52345675')
GO

-- contraseña en texto plano: nico123
INSERT INTO Usuario (NombreCompleto, Telefono, Email, Contrasena, Estado, FechaAceptacionTerminos) VALUES ('Nicolas Pereira','099555006','nico@gmail.com','$2a$11$11Rjnp/8JtVD1cLBC4Ze2ef1GYwikELJWe3YxSLbTHQmQX0SXi1du',1, GETDATE())
INSERT INTO Cliente VALUES (SCOPE_IDENTITY(),'52345676')
GO

-- contraseña en texto plano: sofia123
INSERT INTO Usuario (NombreCompleto, Telefono, Email, Contrasena, Estado, FechaAceptacionTerminos) VALUES ('Sofia Fernandez','099555007','sofia@gmail.com','$2a$11$FCGAxt1fCgnI8.bhrFCSJeV8YUjIk0EEUscyx1dSQHpW.tDkrRxY.',1, GETDATE())
INSERT INTO Cliente VALUES (SCOPE_IDENTITY(),'52345677')
GO

-- contraseña en texto plano: diego123
INSERT INTO Usuario (NombreCompleto, Telefono, Email, Contrasena, Estado, FechaAceptacionTerminos) VALUES ('Diego Alvarez','099555008','diegoa@gmail.com','$2a$11$SVsxbYkDlS8U35NpiDxO4OjsKyWEFUIaNRbOBMHyN6Yso9NxS6Bmu',1, GETDATE())
INSERT INTO Cliente VALUES (SCOPE_IDENTITY(),'52345678')
GO

-- contraseña en texto plano: camila123
INSERT INTO Usuario (NombreCompleto, Telefono, Email, Contrasena, Estado, FechaAceptacionTerminos) VALUES ('Camila Rodriguez','099555009','camila@gmail.com','$2a$11$PsDxWKANCqoOK1fyY2YhnOhRKF5/qsOUc7Cm0j6a..uZRrCaB4ZiO',1, GETDATE())
INSERT INTO Cliente VALUES (SCOPE_IDENTITY(),'52345679')
GO

-- contraseña en texto plano: fede123
INSERT INTO Usuario (NombreCompleto, Telefono, Email, Contrasena, Estado, FechaAceptacionTerminos) VALUES ('Federico Ramos','099555010','fede@gmail.com','$2a$11$8IfVpKVp23e8b5V2xFGUhO7DwiAb.bRfuPCkLAqpNSRTcQNIVH3.6',1, GETDATE())
INSERT INTO Cliente VALUES (SCOPE_IDENTITY(),'52345680')
GO



-- ESCRIBANOS
-- contraseña en texto plano: laura123
INSERT INTO Usuario (NombreCompleto, Telefono, Email, Contrasena, Estado, FechaAceptacionTerminos)
VALUES ('Laura Fernandez', '098111111', 'laura@estudio.com', '$2a$11$llXXvtghK8unawt5eMYblOcvHLjIJMm0.Iztqdl58peMXJ6vexHxu', 1, GETDATE())

INSERT INTO Escribano (IdUsuario, NumCajaProf, DireccionEstudio, Pendiente) VALUES (SCOPE_IDENTITY(), 'CP1001', '18 de Julio 1234', 0)
GO

-- contraseña en texto plano: diego123
INSERT INTO Usuario (NombreCompleto, Telefono, Email, Contrasena, Estado, FechaAceptacionTerminos)
VALUES ('Diego Martinez', '098222222', 'diego@estudio.com', '$2a$11$SVsxbYkDlS8U35NpiDxO4OjsKyWEFUIaNRbOBMHyN6Yso9NxS6Bmu', 0, GETDATE())

INSERT INTO Escribano (IdUsuario, NumCajaProf, DireccionEstudio, Pendiente) VALUES (SCOPE_IDENTITY(), 'CP1002', 'Bulevar Artigas 456', 1)
GO


-- =========================
-- MARCAS
-- =========================

INSERT INTO Marca (NombreMarca) VALUES 
('Toyota'),
('Chevrolet'),
('Volkswagen'),
('Hyundai'),
('Ford')
GO


-- =========================
-- MODELOS
-- =========================

INSERT INTO Modelo (NombreModelo, IdMarca) VALUES
('Corolla', 1),
('Hilux', 1),

('Onix', 2),
('Cruze', 2),

('Gol', 3),
('Vento', 3),

('HB20', 4),
('Tucson', 4),

('Fiesta', 5),
('Ranger', 5)
GO


-- =========================
-- VEHICULOS
-- =========================

-- Juan Perez vende Corolla
INSERT INTO Vehiculo
(
    Precio,
    Kilometraje,
    Ano,
    CajaDeCambios,
    Motorizacion,
    Descripcion,
    IdEstadoPublicacion,
    Latitud,
    Longitud,
    IdModelo,
    IdUsuarioVendedor
)
VALUES
(
    18500,
    54000,
    2020,
    'Automatica',
    'Gas Oil',
    'Toyota Corolla en excelente estado.',
    2,
    -34.9011,
    -56.1645,
    1,
    2
)
GO

-- Maria vende Onix -> "En Tramite" (5): tiene una CompraVenta en proceso
INSERT INTO Vehiculo
(
    Precio,
    Kilometraje,
    Ano,
    CajaDeCambios,
    Motorizacion,
    Descripcion,
    IdEstadoPublicacion,
    Latitud,
    Longitud,
    IdModelo,
    IdUsuarioVendedor
)
VALUES
(
    14500,
    32000,
    2021,
    'Manual',
    'Nafta',
    'Chevrolet Onix muy economico.',
    5,
    -34.9032,
    -56.1881,
    3,
    3
)
GO

-- Carlos vende Ranger -> "Vendido" (6): su CompraVenta fue Finalizada
INSERT INTO Vehiculo
(
    Precio,
    Kilometraje,
    Ano,
    CajaDeCambios,
    Motorizacion,
    Descripcion,
    IdEstadoPublicacion,
    Latitud,
    Longitud,
    IdModelo,
    IdUsuarioVendedor
)
VALUES
(
    32000,
    75000,
    2019,
    'Automatica',
    'Electrico',
    'Ford Ranger doble cabina.',
    6,
    -34.8870,
    -56.1312,
    10,
    4
)
GO

INSERT INTO Vehiculo
(Precio,Kilometraje,Ano,CajaDeCambios,Motorizacion,Descripcion,IdEstadoPublicacion,Latitud,Longitud,IdModelo,IdUsuarioVendedor)
VALUES
(19500,45000,2021,'Automatica','Nafta','Toyota Corolla SEG.',2,-34.901,-56.164,1,7);

INSERT INTO Vehiculo
(Precio,Kilometraje,Ano,CajaDeCambios,Motorizacion,Descripcion,IdEstadoPublicacion,Latitud,Longitud,IdModelo,IdUsuarioVendedor)
VALUES
(28000,60000,2020,'Manual','Gas Oil','Toyota Hilux SR.',2,-34.902,-56.165,2,8);

INSERT INTO Vehiculo
(Precio,Kilometraje,Ano,CajaDeCambios,Motorizacion,Descripcion,IdEstadoPublicacion,Latitud,Longitud,IdModelo,IdUsuarioVendedor)
VALUES
(15500,30000,2022,'Manual','Nafta','Chevrolet Onix LT.',2,-34.903,-56.166,3,9);

INSERT INTO Vehiculo
(Precio,Kilometraje,Ano,CajaDeCambios,Motorizacion,Descripcion,IdEstadoPublicacion,Latitud,Longitud,IdModelo,IdUsuarioVendedor)
VALUES
(21000,55000,2020,'Automatica','Nafta','Chevrolet Cruze LTZ.',2,-34.904,-56.167,4,10);

INSERT INTO Vehiculo
(Precio,Kilometraje,Ano,CajaDeCambios,Motorizacion,Descripcion,IdEstadoPublicacion,Latitud,Longitud,IdModelo,IdUsuarioVendedor)
VALUES
(14500,70000,2019,'Manual','Nafta','Volkswagen Gol Trend.',2,-34.905,-56.168,5,11);

INSERT INTO Vehiculo
(Precio,Kilometraje,Ano,CajaDeCambios,Motorizacion,Descripcion,IdEstadoPublicacion,Latitud,Longitud,IdModelo,IdUsuarioVendedor)
VALUES
(23000,50000,2021,'Automatica','Nafta','Volkswagen Vento Comfortline.',2,-34.906,-56.169,6,12);

INSERT INTO Vehiculo
(Precio,Kilometraje,Ano,CajaDeCambios,Motorizacion,Descripcion,IdEstadoPublicacion,Latitud,Longitud,IdModelo,IdUsuarioVendedor)
VALUES
(17500,42000,2022,'Manual','Nafta','Hyundai HB20 impecable.',2,-34.907,-56.170,7,13);

INSERT INTO Vehiculo
(Precio,Kilometraje,Ano,CajaDeCambios,Motorizacion,Descripcion,IdEstadoPublicacion,Latitud,Longitud,IdModelo,IdUsuarioVendedor)
VALUES
(32000,35000,2022,'Automatica','Nafta','Hyundai Tucson Full.',2,-34.908,-56.171,8,14);

--Fotos

insert into FotoVehiculo(UrlFoto, IdVehiculo)
select F.UrlFoto, V.IdVehiculo
from (
    Values
        ('images/toyotacorolla2020.jpg', 'Toyota Corolla en excelente estado.'),
    ('images/toyotacorolla2021.jpg', 'Toyota Corolla SEG.'),
    ('images/Hilux2020.jpg',         'Toyota Hilux SR.'),
    ('images/onix2022.jpg',          'Chevrolet Onix LT.'),
    ('images/cruze2020.jpg',         'Chevrolet Cruze LTZ.'),
    ('images/gol2019.jpg',           'Volkswagen Gol Trend.'),
    ('images/vento2021.jpg',         'Volkswagen Vento Comfortline.'),
    ('images/hb202022.jpg',          'Hyundai HB20 impecable.'),
    ('images/tucson2022.jpg',        'Hyundai Tucson Full.')
) as F (UrlFoto, Descripcion)
inner join Vehiculo V on V.Descripcion = F.Descripcion
where not exists (
    select 1 from FotoVehiculo X
    where X.IdVehiculo = V.IdVehiculo and X.UrlFoto = F.UrlFoto
);
go


-- SOLICITUDES NOTARIALES


-- Escenario 1: Maria quiere comprar el Corolla de Juan (Pendiente, aun sin decision del escribano)
INSERT INTO SolicitudNotarial
(
    EstadoSolicitud,
    IdUsuarioCliente,
    IdVehiculo
)
VALUES
(
    1,
    3,
    1
)
GO

INSERT INTO SolicitudEscribano
(
    IdSolicitud,
    IdUsuarioEscribano
)
VALUES
(
    1,
    15
)
GO


-- Escenario 2: Juan quiere comprar el Onix de Maria -> Escribano Acepto -> CompraVenta "En Proceso"
INSERT INTO SolicitudNotarial
(
    EstadoSolicitud,
    IdUsuarioCliente,
    IdVehiculo
)
VALUES
(
    2,
    2,
    2
)
GO

INSERT INTO SolicitudEscribano
(
    IdSolicitud,
    IdUsuarioEscribano
)
VALUES
(
    2,
    15
)
GO



-- COMPRA VENTA


-- CompraVenta del Escenario 2: "En Proceso"
INSERT INTO CompraVenta
(
    EstadoCompraVenta,
    IdSolicitud
)
VALUES
(
    1,
    2
)
GO


-- Escenario 3: Maria quiere comprar el Ranger de Carlos -> Escribano Acepto -> CompraVenta "Finalizada" -> Vehiculo Vendido
INSERT INTO SolicitudNotarial
(
    EstadoSolicitud,
    IdUsuarioCliente,
    IdVehiculo
)
VALUES
(
    4,
    3,
    3
)
GO

INSERT INTO SolicitudEscribano
(
    IdSolicitud,
    IdUsuarioEscribano
)
VALUES
(
    3,
    15
)
GO

INSERT INTO CompraVenta
(
    EstadoCompraVenta,
    IdSolicitud
)
VALUES
(
    3,
    3
)
GO


-- Escenario 4: Carlos quiso comprar el Corolla SEG de Lucia -> Escribano Acepto -> CompraVenta "Rechazada" -> Vehiculo vuelve a Aprobada
INSERT INTO SolicitudNotarial
(
    EstadoSolicitud,
    IdUsuarioCliente,
    IdVehiculo
)
VALUES
(
    3,
    4,
    4
)
GO

INSERT INTO SolicitudEscribano
(
    IdSolicitud,
    IdUsuarioEscribano
)
VALUES
(
    4,
    15
)
GO

INSERT INTO CompraVenta
(
    EstadoCompraVenta,
    IdSolicitud
)
VALUES
(
    2,
    4
)
GO




-- CHAT


-- Chat entre Maria y Juan por el Corolla
INSERT INTO Chat (IdVehiculo)
VALUES (1)
GO

INSERT INTO ChatParticipante (IdChat, IdUsuario)
VALUES
(1, 2),
(1, 3)
GO


-- MENSAJES


INSERT INTO Mensaje
(
    IdChat,
    IdUsuarioEmisor,
    Contenido
)
VALUES
(1, 3, 'Hola, el vehiculo sigue disponible?'),

(1, 2, 'Si, sigue disponible.'),

(1, 3, 'Perfecto, me interesa coordinar una visita.')
GO