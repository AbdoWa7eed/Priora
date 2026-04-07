#import "TaskCell.h"

@interface TaskCell ()
@property (strong, nonatomic) UIView *cardView;
@end

@implementation TaskCell

- (void)awakeFromNib {
    [super awakeFromNib];
    [self setupUI];
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) { [self setupUI]; }
    return self;
}

- (void)configureWithTask:(Task *)task {
    self.titleLabel.text = task.title;
    self.subtitleLabel.text = task.taskDescription;
    self.dateLabel.text = [task dueDateString];
        self.priorityLabel.text = [[task priorityString] uppercaseString];
    UIColor *themeColor;
    NSString *iconName;

    switch (task.priority) {
        case TaskPriorityHigh:
            themeColor = [UIColor systemRedColor];
            iconName = @"exclamationmark.circle.fill";
            break;
            
        case TaskPriorityMedium:
            themeColor = [UIColor systemOrangeColor];
            iconName = @"minus.circle.fill";
            break;
            
        case TaskPriorityLow:
        default:
            themeColor = [UIColor systemGreenColor];
            iconName = @"arrow.down.circle.fill";
            break;
    }

    self.priorityLabel.backgroundColor = themeColor;
    self.imageView.image = [UIImage systemImageNamed:iconName];
    self.imageView.tintColor = themeColor;
    self.imageView.layer.borderColor = themeColor.CGColor;
    self.imageView.backgroundColor = [themeColor colorWithAlphaComponent:0.1];
}

- (void)setupUI {
    self.backgroundColor = [UIColor clearColor];
    self.selectionStyle = UITableViewCellSelectionStyleNone;

    self.cardView = [[UIView alloc] init];
    self.cardView.backgroundColor = [UIColor systemBackgroundColor];
    self.cardView.layer.cornerRadius = 16;
    self.cardView.layer.shadowColor = [UIColor blackColor].CGColor;
    self.cardView.layer.shadowOffset = CGSizeMake(0, 1);
    self.cardView.layer.shadowRadius = 4;
    self.cardView.layer.shadowOpacity = 0.05;
    self.cardView.layer.masksToBounds = NO;
    self.cardView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.contentView addSubview:self.cardView];

    NSArray *views = @[self.imageView, self.titleLabel, self.subtitleLabel, self.priorityLabel, self.dateLabel];
    for (UIView *v in views) {
        v.translatesAutoresizingMaskIntoConstraints = NO;
        [self.cardView addSubview:v];
    }

    self.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    self.titleLabel.textColor = [UIColor labelColor];
    self.subtitleLabel.font = [UIFont systemFontOfSize:13];
    self.subtitleLabel.textColor = [UIColor secondaryLabelColor];
    self.dateLabel.font = [UIFont systemFontOfSize:12];
    self.dateLabel.textColor = [UIColor tertiaryLabelColor];

    self.priorityLabel.font = [UIFont boldSystemFontOfSize:11];
    self.priorityLabel.textColor = [UIColor whiteColor];
    self.priorityLabel.layer.cornerRadius = 10;
    self.priorityLabel.layer.masksToBounds = YES;
    self.priorityLabel.textAlignment = NSTextAlignmentCenter;

    self.imageView.layer.cornerRadius = 25;
    self.imageView.layer.borderWidth = 2;
    self.imageView.contentMode = UIViewContentModeCenter;

    [NSLayoutConstraint activateConstraints:@[
        [self.cardView.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:6],
        [self.cardView.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-6],
        [self.cardView.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:12],
        [self.cardView.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-12],

        [self.imageView.leadingAnchor constraintEqualToAnchor:self.cardView.leadingAnchor constant:12],
        [self.imageView.centerYAnchor constraintEqualToAnchor:self.cardView.centerYAnchor],
        [self.imageView.widthAnchor constraintEqualToConstant:50],
        [self.imageView.heightAnchor constraintEqualToConstant:50],

        [self.titleLabel.topAnchor constraintEqualToAnchor:self.cardView.topAnchor constant:12],
        [self.titleLabel.leadingAnchor constraintEqualToAnchor:self.imageView.trailingAnchor constant:12],
        [self.titleLabel.trailingAnchor constraintEqualToAnchor:self.cardView.trailingAnchor constant:-12],

        [self.subtitleLabel.topAnchor constraintEqualToAnchor:self.titleLabel.bottomAnchor constant:4],
        [self.subtitleLabel.leadingAnchor constraintEqualToAnchor:self.titleLabel.leadingAnchor],
        [self.subtitleLabel.trailingAnchor constraintEqualToAnchor:self.titleLabel.trailingAnchor],

        [self.dateLabel.topAnchor constraintEqualToAnchor:self.subtitleLabel.bottomAnchor constant:12],
        [self.dateLabel.leadingAnchor constraintEqualToAnchor:self.titleLabel.leadingAnchor],
        [self.dateLabel.bottomAnchor constraintEqualToAnchor:self.cardView.bottomAnchor constant:-12],

        [self.priorityLabel.centerYAnchor constraintEqualToAnchor:self.dateLabel.centerYAnchor],
        [self.priorityLabel.trailingAnchor constraintEqualToAnchor:self.cardView.trailingAnchor constant:-12],
        [self.priorityLabel.widthAnchor constraintGreaterThanOrEqualToConstant:65],
        [self.priorityLabel.heightAnchor constraintEqualToConstant:20]
    ]];
}


@end
