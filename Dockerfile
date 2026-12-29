# Definindo imagem base do container
FROM mathworks/matlab:r2026a

# Ativando usuário root
USER root

# Instalando dependências
RUN apt-get update && \
	apt-get install -y \
		wget \
		fluxbox \
		xvfb \
		x11vnc \
		dbus-x11 && \
	apt-get clean && \
	rm -rf /var/lib/apt/lists/*

# Definindo diretório padrão
WORKDIR /home/matlab

# Instalando e configurando MPM
RUN wget -q https://www.mathworks.com/mpm/glnxa64/mpm && \
	chmod +x mpm

# Instalando Produtos necessários para Controle
RUN ./mpm install \
	--release=R2026a \  
	--matlabroot=/opt/matlab/R2026a \
	--products \  
	Simulink \  
	Control_System_Toolbox \  
	System_Identification_Toolbox \  
	Simulink_Control_Design

# Voltando para usuário matlab
USER matlab