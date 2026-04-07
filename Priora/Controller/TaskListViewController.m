//
//  TaskListViewController.m
//  Priora
//
//  Created by Abdelrahman on 06/04/2026.
//
#import "TaskListViewController.h"
#import "TaskCell.h"
#import "AddTaskViewController.h"
@interface TaskListViewController () <UITableViewDelegate, UITableViewDataSource>
@property (weak, nonatomic) IBOutlet UISearchBar *searchBar;
@property (weak, nonatomic) IBOutlet UISegmentedControl *segmentControl;
@property (weak, nonatomic) IBOutlet UITableView *tasksTableView;
@property (strong, nonatomic) NSMutableArray *tasks;
@end

@implementation TaskListViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupNavigation];
    [self setupSearchAndSegment];
    [self setupTableView];
}

- (IBAction)addTaskAction:(id)sender {
    AddTaskViewController *vc = [self.storyboard instantiateViewControllerWithIdentifier:@"AddTaskViewController"];
    
    vc.modalPresentationStyle = UIModalPresentationPageSheet;
        
        if (@available(iOS 15.0, *)) {
            UISheetPresentationController *sheet = vc.sheetPresentationController;
            if (sheet) {
                sheet.detents = @[
                    [UISheetPresentationControllerDetent mediumDetent],
                    [UISheetPresentationControllerDetent largeDetent]
                ];
                
                sheet.prefersGrabberVisible = YES;
                
                sheet.preferredCornerRadius = 24.0;
            }
        }
        
    [self presentViewController:vc animated:YES completion:nil];
    
}


- (void)setupNavigation {
    UILabel *titleLabel = [[UILabel alloc] init];
    titleLabel.text = @"Priora";
    titleLabel.font = [UIFont boldSystemFontOfSize:32];
    titleLabel.textColor = [UIColor labelColor];
    [titleLabel sizeToFit];
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:titleLabel];
    self.navigationItem.title = @"";
}

- (void)setupSearchAndSegment {
    self.searchBar.backgroundImage = [UIImage new];
    self.searchBar.searchTextField.backgroundColor = [UIColor systemGray6Color];
    self.searchBar.searchTextField.layer.cornerRadius = 12;
    
    self.searchBar.translatesAutoresizingMaskIntoConstraints = NO;
    self.segmentControl.translatesAutoresizingMaskIntoConstraints = NO;
    
    [NSLayoutConstraint activateConstraints:@[
        [self.searchBar.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [self.searchBar.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:12],
        [self.searchBar.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-12],
        [self.searchBar.heightAnchor constraintEqualToConstant:60],

        [self.segmentControl.topAnchor constraintEqualToAnchor:self.searchBar.bottomAnchor constant:10],
        [self.segmentControl.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:12],
        [self.segmentControl.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-12],
        [self.segmentControl.heightAnchor constraintEqualToConstant:32]
    ]];

    [self.segmentControl setTitleTextAttributes:@{NSForegroundColorAttributeName: [UIColor secondaryLabelColor]} forState:UIControlStateNormal];
    [self.segmentControl setTitleTextAttributes:@{NSForegroundColorAttributeName: [UIColor whiteColor]} forState:UIControlStateSelected];
    self.segmentControl.selectedSegmentTintColor = [UIColor systemBlueColor];
    self.segmentControl.backgroundColor = [UIColor systemGray6Color];
}

- (void)setupTableView {
    self.tasks = [@[
        @{@"title": @"Quarterly Review Deck", @"subtitle": @"Finalize slides for Q3 stakeholders.", @"priority": @"HIGH", @"date": @"Today, 4:00 PM"},
        @{@"title": @"Fix Login Bug", @"subtitle": @"Users can't login with Google.", @"priority": @"HIGH", @"date": @"Today, 6:00 PM"},
        @{@"title": @"Team Meeting", @"subtitle": @"Weekly sync with the design team.", @"priority": @"MEDIUM", @"date": @"Tomorrow, 10:00 AM"},
        @{@"title": @"Update README", @"subtitle": @"Add setup instructions.", @"priority": @"LOW", @"date": @"Apr 9, 2:00 PM"},
    ] mutableCopy];

    self.tasksTableView.dataSource = self;
    self.tasksTableView.delegate = self;
    self.tasksTableView.backgroundColor = [UIColor clearColor];
    self.tasksTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tasksTableView.rowHeight = UITableViewAutomaticDimension;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.tasks.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    TaskCell *cell = [tableView dequeueReusableCellWithIdentifier:@"TaskCell" forIndexPath:indexPath];
    [cell configureWithTask:self.tasks[indexPath.row]];
    return cell;
}

- (UISwipeActionsConfiguration *)tableView:(UITableView *)tableView trailingSwipeActionsConfigurationForRowAtIndexPath:(NSIndexPath *)indexPath {
    UIContextualAction *deleteAction = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleDestructive title:@"Delete" handler:^(UIContextualAction *action, UIView *sourceView, void (^completionHandler)(BOOL)) {
        [self.tasks removeObjectAtIndex:indexPath.row];
        [tableView deleteRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationFade];
        completionHandler(YES);
    }];
    deleteAction.image = [UIImage systemImageNamed:@"trash"];
    return [UISwipeActionsConfiguration configurationWithActions:@[deleteAction]];
}

@end
