//
//  AppConfig.swift
//  Swift生命周期组件化项目
//
//  应用程序配置模型
//  定义了应用程序的基础配置结构
//

import Foundation

/// 应用程序配置结构体
/// 包含应用程序运行所需的基础配置信息
struct AppConfig {
    
    /// API 基础URL
    let baseURL: String
    
    /// 是否启用调试模式
    let enableDebugMode: Bool
    
    /// 是否启用分析功能
    let enableAnalytics: Bool
    
    /// API请求超时时间
    let apiTimeout: TimeInterval
    
    /// 最大重试次数
    let maxRetries: Int
    
    /// 应用主题设置
    let theme: String
    
    /// 支持的语言列表
    let supportedLanguages: [String]
    
    /// 是否启用日志功能
    let enableLogging: Bool
    
    /// 数据库配置
    let database: DatabaseConfig
    
    /// 网络配置
    let network: NetworkConfig
    
    // MARK: - 初始化器
    
    /// 构造函数
    /// - Parameters:
    ///   - baseURL: API基础URL
    ///   - enableDebugMode: 是否启用调试模式
    ///   - enableAnalytics: 是否启用分析功能
    ///   - apiTimeout: API超时时间
    ///   - maxRetries: 最大重试次数
    init(baseURL: String = "", 
         enableDebugMode: Bool = false, 
         enableAnalytics: Bool = true, 
         apiTimeout: TimeInterval = 30.0, 
         maxRetries: Int = 3) {
        
        self.baseURL = baseURL
        self.enableDebugMode = enableDebugMode
        self.enableAnalytics = enableAnalytics
        self.apiTimeout = apiTimeout
        self.maxRetries = maxRetries
        
        // 默认配置
        self.theme = "default"
        self.supportedLanguages = ["zh-CN", "en-US"]
        self.enableLogging = enableDebugMode
        
        // 初始化数据库配置
        self.database = DatabaseConfig()
        
        // 初始化网络配置
        self.network = NetworkConfig(
            baseURL: baseURL,
            timeout: apiTimeout,
            maxRetries: maxRetries
        )
    }
    
    /// 获取配置的详细信息
    /// - Returns: 配置信息字典
    func getConfigurationInfo() -> [String: Any] {
        return [
            "baseURL": baseURL,
            "debugMode": enableDebugMode,
            "analytics": enableAnalytics,
            "apiTimeout": apiTimeout,
            "maxRetries": maxRetries,
            "theme": theme,
            "supportedLanguages": supportedLanguages,
            "loggingEnabled": enableLogging
        ]
    }
}

/// 数据库配置结构体
struct DatabaseConfig {
    /// 数据库名称
    let databaseName: String = "AppDatabase"
    
    /// 数据库版本
    let version: Int = 1
    
    /// 是否启用数据加密
    let encryptionEnabled: Bool = true
    
    /// 自动备份启用
    let autoBackupEnabled: Bool = true
    
    /// 备份间隔（小时）
    let backupInterval: TimeInterval = 24 * 60 * 60 // 24小时
    
    /// 数据库配置信息
    var configInfo: [String: Any] {
        return [
            "databaseName": databaseName,
            "version": version,
            "encryptionEnabled": encryptionEnabled,
            "autoBackupEnabled": autoBackupEnabled,
            "backupInterval": backupInterval
        ]
    }
}

/// 网络配置结构体
struct NetworkConfig {
    /// 基础URL
    let baseURL: String
    
    /// 连接超时
    let timeout: TimeInterval
    
    /// 最大重试次数
    let maxRetries: Int
    
    /// 是否启用SSL证书验证
    let sslValidationEnabled: Bool = true
    
    /// 是否启用网络监控
    let networkMonitoringEnabled: Bool = true
    
    /// 网络配置信息
    var configInfo: [String: Any] {
        return [
            "baseURL": baseURL,
            "timeout": timeout,
            "maxRetries": maxRetries,
            "sslValidationEnabled": sslValidationEnabled,
            "networkMonitoringEnabled": networkMonitoringEnabled
        ]
    }
}