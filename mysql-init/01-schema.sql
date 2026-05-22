CREATE DATABASE IF NOT EXISTS `research_paper_db`
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `research_paper_db`;

CREATE TABLE IF NOT EXISTS `schema_snapshot_history`
(
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `schema_snapshot_name` VARCHAR(200) NOT NULL UNIQUE COMMENT 'ID of the schema snapshot.',
    `fluent_schema_version` VARCHAR(200) NOT NULL COMMENT 'Version of fluent schema which generates the schema snapshot history.',
    PRIMARY KEY (`id`),
    KEY `idx_schema_snapshot_name` (`schema_snapshot_name`)
)
ENGINE = InnoDB
AUTO_INCREMENT = 1
COMMENT 'History (tracking) of table schema changes produced by fluent schema.';

CREATE TABLE IF NOT EXISTS `config_setting`
(
    `key` VARCHAR(500) NULL COMMENT 'key of setting',
    `value` TEXT NULL COMMENT 'value of setting',
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT 'The ID of the record',
    `creator_id` BIGINT NOT NULL DEFAULT 0 COMMENT 'The ID of the creator of this record',
    `creation_time` DATETIME NULL DEFAULT NOW() COMMENT 'The creation time of this record',
    `modifier_id` BIGINT NOT NULL DEFAULT 0 COMMENT 'The ID of the user who made the modification to this record',
    `modification_time` DATETIME NULL DEFAULT NOW() ON UPDATE NOW() COMMENT 'Last modification time of the record',
    PRIMARY KEY (`id`),
    KEY `key` (`key`)
)
ENGINE = InnoDB
AUTO_INCREMENT = 1;

CREATE TABLE IF NOT EXISTS `entity_base`
(
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT 'The ID of the record',
    `creator_id` BIGINT NOT NULL DEFAULT 0 COMMENT 'The ID of the creator of this record',
    `creation_time` DATETIME NULL DEFAULT NOW() COMMENT 'The creation time of this record',
    `modifier_id` BIGINT NOT NULL DEFAULT 0 COMMENT 'The ID of the user who made the modification to this record',
    `modification_time` DATETIME NULL DEFAULT NOW() ON UPDATE NOW() COMMENT 'Last modification time of the record',
    PRIMARY KEY (`id`)
)
ENGINE = InnoDB
AUTO_INCREMENT = 1;

CREATE TABLE IF NOT EXISTS `overview_info`
(
    `task_id` BIGINT NOT NULL COMMENT 'Task id of task',
    `topic` VARCHAR(1000) NULL COMMENT 'Topic of overview',
    `state` VARCHAR(50) NULL COMMENT 'State of overview',
    `paper_ids` VARCHAR(1000) NULL COMMENT 'Paper id list of overview',
    `overview` VARCHAR(1000) NULL COMMENT 'A part of overview',
    `overview_id` BIGINT NOT NULL COMMENT 'A complete overview',
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT 'The ID of the record',
    `creator_id` BIGINT NOT NULL DEFAULT 0 COMMENT 'The ID of the creator of this record',
    `creation_time` DATETIME NULL DEFAULT NOW() COMMENT 'The creation time of this record',
    `modifier_id` BIGINT NOT NULL DEFAULT 0 COMMENT 'The ID of the user who made the modification to this record',
    `modification_time` DATETIME NULL DEFAULT NOW() ON UPDATE NOW() COMMENT 'Last modification time of the record',
    PRIMARY KEY (`id`)
)
ENGINE = InnoDB
AUTO_INCREMENT = 1;

CREATE TABLE IF NOT EXISTS `paper_info`
(
    `title` VARCHAR(500) NULL COMMENT 'Title of paper',
    `authors` TEXT NULL COMMENT 'Authors of paper',
    `published_date` DATETIME NULL COMMENT 'Published time of paper',
    `paper_abstract` TEXT NULL COMMENT 'Abstract of paper',
    `ai_abstract` TEXT NULL COMMENT 'AI abstract of paper',
    `doi` VARCHAR(500) NULL UNIQUE COMMENT 'DOI of paper',
    `venue_id` BIGINT NOT NULL DEFAULT 0 COMMENT 'ID of venue',
    `citations` INT NULL DEFAULT 0 COMMENT 'Citations of paper',
    `keywords` TEXT NULL COMMENT 'Keywords of paper',
    `source` VARCHAR(200) NULL COMMENT 'Source of paper',
    `pdf_url` TEXT NULL COMMENT 'Pdf url of paper',
    `abstract_url` TEXT NULL COMMENT 'Abstract url of paper',
    `oss_name` VARCHAR(500) NULL COMMENT 'Oss name',
    `pdf_oss_status` INT NOT NULL DEFAULT 0 COMMENT 'PDF OSS status',
    `ai_abstract_status` INT NOT NULL DEFAULT 0 COMMENT 'AI abstract status',
    `keywords_status` INT NOT NULL DEFAULT 0 COMMENT 'Keywords status',
    `metadata_status` INT NOT NULL DEFAULT 0 COMMENT 'Metadata enrich status',
    `venue_status` INT NOT NULL DEFAULT 0 COMMENT 'Venue enrich status',
    `recommend_status` INT NOT NULL DEFAULT 0 COMMENT 'Recommend status',
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT 'The ID of the record',
    `creator_id` BIGINT NOT NULL DEFAULT 0 COMMENT 'The ID of the creator of this record',
    `creation_time` DATETIME NULL DEFAULT NOW() COMMENT 'The creation time of this record',
    `modifier_id` BIGINT NOT NULL DEFAULT 0 COMMENT 'The ID of the user who made the modification to this record',
    `modification_time` DATETIME NULL DEFAULT NOW() ON UPDATE NOW() COMMENT 'Last modification time of the record',
    PRIMARY KEY (`id`),
    KEY `idx_title` (`title`),
    KEY `idx_time` (`published_date`)
)
ENGINE = InnoDB
AUTO_INCREMENT = 1;

CREATE TABLE IF NOT EXISTS `paper_job`
(
    `task_id` BIGINT NOT NULL COMMENT 'ID of task',
    `paper_id` BIGINT NOT NULL DEFAULT 0 COMMENT 'ID of paper',
    `job_type` INT NOT NULL COMMENT 'Type of job',
    `status` INT NOT NULL DEFAULT 0 COMMENT 'Status of job',
    `retry_count` INT NOT NULL DEFAULT 0 COMMENT 'Retry count of job',
    `max_retry_count` INT NOT NULL DEFAULT 3 COMMENT 'Max retry count of job',
    `next_run_time` DATETIME NULL COMMENT 'Next run time of job',
    `started_time` DATETIME NULL COMMENT 'Started time of job',
    `finished_time` DATETIME NULL COMMENT 'Finished time of job',
    `error_message` TEXT NULL COMMENT 'Error message of job',
    `payload` LONGTEXT NULL COMMENT 'Job input payload json',
    `job_key` VARCHAR(255) NULL UNIQUE COMMENT 'Unique key of paper job',
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT 'The ID of the record',
    `creator_id` BIGINT NOT NULL DEFAULT 0 COMMENT 'The ID of the creator of this record',
    `creation_time` DATETIME NULL DEFAULT NOW() COMMENT 'The creation time of this record',
    `modifier_id` BIGINT NOT NULL DEFAULT 0 COMMENT 'The ID of the user who made the modification to this record',
    `modification_time` DATETIME NULL DEFAULT NOW() ON UPDATE NOW() COMMENT 'Last modification time of the record',
    PRIMARY KEY (`id`),
    KEY `idx_status` (`status`),
    KEY `idx_task_id` (`task_id`),
    KEY `idx_paper_id` (`paper_id`),
    KEY `idx_next_run_time` (`next_run_time`),
    KEY `idx_job_type` (`job_type`)
)
ENGINE = InnoDB
AUTO_INCREMENT = 1;

CREATE TABLE IF NOT EXISTS `search_task`
(
    `user_id` BIGINT NOT NULL DEFAULT 0 COMMENT 'ID of user',
    `search_prompt` TEXT NULL COMMENT 'Search prompt of search task',
    `prompt_understanding` TEXT NULL COMMENT 'Query understanding of search prompt',
    `query_generation` TEXT NULL COMMENT 'Query Generation of Query understanding',
    `search_tags` VARCHAR(500) NULL COMMENT 'Tags of search task',
    `state` INT NOT NULL DEFAULT 0 COMMENT 'State of search task',
    `error_message` VARCHAR(2048) NULL COMMENT 'Message of error',
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT 'The ID of the record',
    `creator_id` BIGINT NOT NULL DEFAULT 0 COMMENT 'The ID of the creator of this record',
    `creation_time` DATETIME NULL DEFAULT NOW() COMMENT 'The creation time of this record',
    `modifier_id` BIGINT NOT NULL DEFAULT 0 COMMENT 'The ID of the user who made the modification to this record',
    `modification_time` DATETIME NULL DEFAULT NOW() ON UPDATE NOW() COMMENT 'Last modification time of the record',
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_state` (`state`)
)
ENGINE = InnoDB
AUTO_INCREMENT = 1;

CREATE TABLE IF NOT EXISTS `task_paper_relation`
(
    `task_id` BIGINT NULL COMMENT 'Task id of relation',
    `paper_id` BIGINT NULL COMMENT 'Paper id of relation',
    `star` INT NULL COMMENT 'start of relation',
    `recommendation_markdown` TEXT NULL COMMENT 'recommendation of relation',
    `reasons` TEXT NULL COMMENT 'reasons of recommendation',
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT 'The ID of the record',
    `creator_id` BIGINT NOT NULL DEFAULT 0 COMMENT 'The ID of the creator of this record',
    `creation_time` DATETIME NULL DEFAULT NOW() COMMENT 'The creation time of this record',
    `modifier_id` BIGINT NOT NULL DEFAULT 0 COMMENT 'The ID of the user who made the modification to this record',
    `modification_time` DATETIME NULL DEFAULT NOW() ON UPDATE NOW() COMMENT 'Last modification time of the record',
    PRIMARY KEY (`id`),
    KEY `idx_task_id` (`task_id`),
    KEY `idx_paper_id` (`paper_id`)
)
ENGINE = InnoDB
AUTO_INCREMENT = 1;

CREATE TABLE IF NOT EXISTS `venue_info`
(
    `standard_name` VARCHAR(500) NULL UNIQUE COMMENT 'Standard Name of venue',
    `acronym` VARCHAR(100) NULL UNIQUE COMMENT 'acronym of venue',
    `type` INT NOT NULL COMMENT 'Type of venue',
    `sci_rank` VARCHAR(20) NULL COMMENT 'SCI rank of venue',
    `ccf_rank` VARCHAR(20) NULL COMMENT 'CCF rank of venue',
    `sci_if` DOUBLE NULL COMMENT 'SCI IF of venue',
    `sci_up_small` VARCHAR(200) NULL COMMENT 'SCI Up Small rank of venue',
    `sci_up` VARCHAR(100) NULL COMMENT 'SCI Up rank of venue',
    `core_rank` VARCHAR(20) NULL COMMENT 'Core rank of venue',
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT 'The ID of the record',
    `creator_id` BIGINT NOT NULL DEFAULT 0 COMMENT 'The ID of the creator of this record',
    `creation_time` DATETIME NULL DEFAULT NOW() COMMENT 'The creation time of this record',
    `modifier_id` BIGINT NOT NULL DEFAULT 0 COMMENT 'The ID of the user who made the modification to this record',
    `modification_time` DATETIME NULL DEFAULT NOW() ON UPDATE NOW() COMMENT 'Last modification time of the record',
    PRIMARY KEY (`id`),
    KEY `idx_type` (`type`)
)
ENGINE = InnoDB
AUTO_INCREMENT = 1;

INSERT IGNORE INTO `schema_snapshot_history` (`schema_snapshot_name`, `fluent_schema_version`)
VALUES
    ('SchemaSnapshot', '1.0-SNAPSHOT');